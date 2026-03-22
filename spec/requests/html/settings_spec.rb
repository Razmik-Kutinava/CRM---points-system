# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Settings (HTML)", type: :request do
  let(:rop) { create_user(role: :rop) }
  let(:mop) { create_user(role: :mop) }

  before { ensure_setting }

  def full_setting_params(overrides = {})
    s = Setting.instance.reload
    {
      weights: s.weights.presence || {},
      sla_rules: (s.sla_rules || {}).merge(overrides.fetch(:sla_rules, {})),
      notification_settings: s.notification_settings || {},
      close_probabilities: s.close_probabilities || {}
    }
  end

  it "РОП сохраняет настройки (PATCH) и обновляет SLA" do
    sign_in rop, scope: :user

    patch setting_path,
          params: {
            setting: full_setting_params(sla_rules: { "max_days_in_status" => 77 })
          }

    expect(response).to redirect_to(setting_path)
    expect(flash[:notice]).to be_present
    expect(Setting.instance.reload.sla_rules["max_days_in_status"]).to eq(77)
  end

  it "МОП не открывает /settings" do
    sign_in mop, scope: :user
    get setting_path

    expect(response).to have_http_status(:found)
    expect(response).to redirect_to(root_path)
  end
end
