# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Leads", type: :request do
  let(:mop) { create_user(role: :mop) }

  describe "without session" do
    it "rejects index" do
      get api_v1_leads_path
      expect(response).to have_http_status(:found).or have_http_status(:unauthorized)
    end
  end

  describe "with session" do
    before { sign_in mop, scope: :user }

    it "lists leads" do
      create_lead_for(mop)
      get api_v1_leads_path
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to be_a(Array).or be_a(Hash)
    end

    it "creates a lead" do
      post api_v1_leads_path,
           params: {
             lead: {
               company: "API Co",
               lpr: "Иванов",
               amount: "250000",
               status: "Новый лид",
               responsible_id: mop.id
             }
           },
           as: :json
      expect(response).to have_http_status(:created)
      json = response.parsed_body
      expect(json["company"]).to eq("API Co") if json.is_a?(Hash)
    end

    it "returns 422 on invalid create" do
      post api_v1_leads_path, params: { lead: { company: "" } }, as: :json
      expect(response.status).to eq(422)
    end

    it "updates a lead" do
      lead = create_lead_for(mop)
      patch api_v1_lead_path(lead),
            params: { lead: { next_step: "Шаг из API" } },
            as: :json
      expect(response).to have_http_status(:ok)
      expect(lead.reload.next_step).to eq("Шаг из API")
    end

    it "shows a lead" do
      lead = create_lead_for(mop)
      get api_v1_lead_path(lead)
      expect(response).to have_http_status(:ok)
    end

    it "forbids destroy for МОП" do
      lead = create_lead_for(mop)
      expect do
        delete api_v1_lead_path(lead)
      end.not_to change(Lead, :count)
      expect(response).to have_http_status(:forbidden)
    end

    it "destroys a lead as РОП" do
      rop = create_user(role: :rop)
      sign_in rop, scope: :user
      lead = create_lead_for(mop)
      expect do
        delete api_v1_lead_path(lead)
      end.to change(Lead, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end
end
