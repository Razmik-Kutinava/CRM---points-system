# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Dashboard (HTML)", type: :request do
  let(:mop) { create_user(role: :mop) }
  let(:rop) { create_user(role: :rop) }

  it "МОП получает дашборд со своими блоками" do
    create_lead_for(mop, company: "ДашбордМОП")
    sign_in mop, scope: :user

    get dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Дашборд")
    expect(response.body).to include("Горячие лиды")
  end

  it "РОП получает дашборд с таблицей МОПов / прогнозом" do
    sign_in rop, scope: :user
    get dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Прогноз")
    expect(response.body).to include("Эффективность МОПов")
  end
end
