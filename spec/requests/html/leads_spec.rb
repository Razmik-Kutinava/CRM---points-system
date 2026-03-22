# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Leads (HTML)", type: :request do
  let(:mop_a) { create_user(role: :mop, email: "mopa_#{SecureRandom.hex(4)}@html.test") }
  let(:mop_b) { create_user(role: :mop, email: "mopb_#{SecureRandom.hex(4)}@html.test") }
  let(:rop) { create_user(role: :rop, email: "rop_#{SecureRandom.hex(4)}@html.test") }

  describe "GET /leads" do
    it "МОП видит только свои лиды" do
      mine = create_lead_for(mop_a, company: "МОЙ_ЛИД")
      create_lead_for(mop_b, company: "ЧУЖОЙ_СЕКРЕТ")

      sign_in mop_a, scope: :user
      get leads_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("МОЙ_ЛИД")
      expect(response.body).not_to include("ЧУЖОЙ_СЕКРЕТ")
    end

    it "РОП видит лиды всех МОПов" do
      create_lead_for(mop_a, company: "ЛидА")
      create_lead_for(mop_b, company: "ЛидБ")

      sign_in rop, scope: :user
      get leads_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ЛидА")
      expect(response.body).to include("ЛидБ")
    end
  end

  describe "DELETE /leads/:id" do
    it "МОП не может удалить лид (редирект, запись остаётся)" do
      lead = create_lead_for(mop_a)
      sign_in mop_a, scope: :user

      expect do
        delete lead_path(lead)
      end.not_to change(Lead, :count)

      expect(response).to have_http_status(:see_other).or have_http_status(:found)
      expect(Lead.exists?(lead.id)).to be true
    end

    it "РОП удаляет лид" do
      lead = create_lead_for(mop_a)
      sign_in rop, scope: :user

      expect do
        delete lead_path(lead)
      end.to change(Lead, :count).by(-1)

      expect(response).to redirect_to(leads_path)
    end
  end

  describe "PATCH /leads/:id (ответственный)" do
    it "МОП не меняет responsible_id даже если передан в форме" do
      lead = create_lead_for(mop_a)
      sign_in mop_a, scope: :user

      patch lead_path(lead),
            params: {
              lead: {
                company: lead.company,
                lpr: lead.lpr,
                amount: lead.amount,
                status: lead.status,
                responsible_id: mop_b.id,
                next_step: "Шаг",
                next_date: Date.current + 1.day
              }
            }

      expect(response).to have_http_status(:see_other).or have_http_status(:found)
      expect(lead.reload.responsible_id).to eq(mop_a.id)
    end

    it "РОП переназначает лида другому МОПу" do
      lead = create_lead_for(mop_a)
      sign_in rop, scope: :user

      patch lead_path(lead),
            params: {
              lead: {
                company: lead.company,
                lpr: lead.lpr,
                amount: lead.amount,
                status: lead.status,
                responsible_id: mop_b.id
              }
            }

      expect(response).to redirect_to(lead_path(lead))
      expect(lead.reload.responsible_id).to eq(mop_b.id)
    end
  end
end
