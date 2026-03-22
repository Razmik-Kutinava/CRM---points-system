# frozen_string_literal: true

module Api
  module V1
    class CommunicationLogsController < BaseController
      before_action :set_communication_log, only: %i[show update destroy]

      def index
        @communication_logs = policy_scope(CommunicationLog)
        authorize CommunicationLog
        render json: @communication_logs
      end

      def show
        authorize @communication_log
        render json: @communication_log
      end

      def create
        @communication_log = CommunicationLog.new(communication_log_params)
        authorize @communication_log
        if @communication_log.save
          render json: @communication_log, status: :created
        else
          render json: { errors: @communication_log.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @communication_log
        if @communication_log.update(communication_log_params)
          render json: @communication_log
        else
          render json: { errors: @communication_log.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @communication_log
        @communication_log.destroy!
        head :no_content
      end

      private

      def set_communication_log
        @communication_log = CommunicationLog.find(params[:id])
      end

      def communication_log_params
        permit_record(CommunicationLog, :communication_log)
      end
    end
  end
end
