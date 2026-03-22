# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Notifications", type: :request do
  let(:user) { create_user(role: :mop) }
  let(:lead) { create_lead_for(user) }

  before { sign_in user, scope: :user }

  let!(:notification) do
    Notification.create!(
      user: user,
      lead: lead,
      notification_type: "test",
      title: "Тестовое уведомление",
      message: "Текст"
    )
  end

  it "lists notifications" do
    get api_v1_notifications_path
    expect(response).to have_http_status(:ok)
  end

  it "shows notification" do
    get api_v1_notification_path(notification)
    expect(response).to have_http_status(:ok)
  end

  it "updates notification read flag" do
    patch api_v1_notification_path(notification),
          params: { notification: { read: true } },
          as: :json
    expect(response).to have_http_status(:ok)
    expect(notification.reload.read).to be true
  end
end
