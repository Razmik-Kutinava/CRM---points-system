# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::LeadHistories", type: :request do
  let(:user) { create_user(role: :mop) }
  let(:lead) { create_lead_for(user) }

  before { sign_in user, scope: :user }

  it "lists lead_histories" do
    get api_v1_lead_histories_path
    expect(response).to have_http_status(:ok)
  end

  it "creates lead_history" do
    post api_v1_lead_histories_path,
         params: {
           lead_history: {
             lead_id: lead.id,
             user_id: user.id,
             event_type: "comment",
             comment: "Тест API"
           }
         },
         as: :json
    expect(response).to have_http_status(:created)
  end
end
