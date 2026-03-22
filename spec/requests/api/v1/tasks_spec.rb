# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Tasks", type: :request do
  let(:mop) { create_user(role: :mop) }
  let(:rop) { create_user(role: :rop) }
  let(:lead) { create_lead_for(mop) }

  before { sign_in rop, scope: :user }

  it "lists tasks" do
    get api_v1_tasks_path
    expect(response).to have_http_status(:ok)
  end

  it "creates task" do
    post api_v1_tasks_path,
         params: {
           task: {
             title: "Задача из RSpec",
             assigned_to_id: mop.id,
             created_by_id: rop.id,
             lead_id: lead.id
           }
         },
         as: :json
    expect(response).to have_http_status(:created)
  end
end
