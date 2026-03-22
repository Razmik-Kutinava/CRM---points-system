# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Settings", type: :request do
  let(:user) { create_user(role: :rop) }

  before { sign_in user, scope: :user }

  it "shows settings singleton" do
    ensure_setting
    get api_v1_settings_path
    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json).to have_key("weights") if json.is_a?(Hash)
  end

  it "updates sla_rules" do
    ensure_setting
    patch api_v1_settings_path,
          params: {
            setting: {
              sla_rules: { max_days_in_status: 12 }
            }
          },
          as: :json
    expect(response).to have_http_status(:ok)
    expect(Setting.instance.reload.sla_rules["max_days_in_status"]).to eq(12)
  end
end
