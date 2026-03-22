# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::PostponeHistories", type: :request do
  let(:user) { create_user(role: :mop) }
  let(:lead) { create_lead_for(user) }

  before { sign_in user, scope: :user }

  it "lists postpone_histories" do
    get api_v1_postpone_histories_path
    expect(response).to have_http_status(:ok)
  end

  it "creates postpone_history" do
    post api_v1_postpone_histories_path,
         params: {
           postpone_history: {
             lead_id: lead.id,
             user_id: user.id,
             old_date: Date.current,
             new_date: 1.week.from_now.to_date
           }
         },
         as: :json
    expect(response).to have_http_status(:created)
  end
end
