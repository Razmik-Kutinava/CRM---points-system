# frozen_string_literal: true

module Api
  module V1
    class NotificationsController < BaseController
      before_action :set_notification, only: %i[show update]

      def index
        @notifications = policy_scope(Notification)
        authorize Notification
        render json: @notifications
      end

      def show
        authorize @notification
        render json: @notification
      end

      def update
        authorize @notification
        if @notification.update(notification_params)
          render json: @notification
        else
          render json: { errors: @notification.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_notification
        @notification = Notification.find(params[:id])
      end

      def notification_params
        permit_record(Notification, :notification)
      end
    end
  end
end
