# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::CommunicationLogs", type: :request do
  let(:user) { create_user(role: :mop) }
  let(:lead) { create_lead_for(user) }

  before { sign_in user, scope: :user }

  it "lists communication_logs" do
    get api_v1_communication_logs_path
    expect(response).to have_http_status(:ok)
  end

  it "creates communication_log" do
    post api_v1_communication_logs_path,
         params: {
           communication_log: {
             lead_id: lead.id,
             user_id: user.id,
             communication_type: "call",
             content: "Звонок"
           }
         },
         as: :json
    expect(response).to have_http_status(:created)
  end
end
