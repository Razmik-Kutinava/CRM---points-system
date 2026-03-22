# frozen_string_literal: true

module Api
  module V1
    class LeadHistoriesController < BaseController
      before_action :set_lead_history, only: %i[show update destroy]

      def index
        @lead_histories = policy_scope(LeadHistory)
        authorize LeadHistory
        render json: @lead_histories
      end

      def show
        authorize @lead_history
        render json: @lead_history
      end

      def create
        @lead_history = LeadHistory.new(lead_history_params)
        authorize @lead_history
        if @lead_history.save
          render json: @lead_history, status: :created
        else
          render json: { errors: @lead_history.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @lead_history
        if @lead_history.update(lead_history_params)
          render json: @lead_history
        else
          render json: { errors: @lead_history.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @lead_history
        @lead_history.destroy!
        head :no_content
      end

      private

      def set_lead_history
        @lead_history = LeadHistory.find(params[:id])
      end

      def lead_history_params
        permit_record(LeadHistory, :lead_history)
      end
    end
  end
end
