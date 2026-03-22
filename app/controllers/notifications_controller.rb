# frozen_string_literal: true

class NotificationsController < ApplicationController
  before_action :authenticate_user!

  def index
    authorize Notification
    @notifications = policy_scope(Notification).order(created_at: :desc).limit(200)
  end

  def update
    @notification = policy_scope(Notification).find(params[:id])
    authorize @notification
    @notification.update!(read: true, read_at: Time.current)
    redirect_back fallback_location: notifications_path, notice: "Отмечено прочитанным"
  end
end
