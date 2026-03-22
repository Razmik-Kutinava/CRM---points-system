# frozen_string_literal: true

module Api
  module V1
    class SettingsController < BaseController
      before_action :set_setting

      def show
        authorize @setting
        render json: @setting
      end

      def update
        authorize @setting
        if @setting.update(setting_params)
          render json: @setting
        else
          render json: { errors: @setting.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_setting
        @setting = Setting.instance
      end

      def setting_params
        params.require(:setting).permit(
          weights: {},
          sla_rules: {},
          close_probabilities: {},
          cross_sell_rules: {},
          notification_settings: {}
        )
      end
    end
  end
end
