# frozen_string_literal: true

module Api
  module V1
    class LeadsController < BaseController
      before_action :set_lead, only: %i[show update destroy]

      def index
        @leads = policy_scope(Lead)
        authorize Lead
        render json: @leads
      end

      def show
        authorize @lead
        render json: @lead
      end

      def create
        @lead = Lead.new(lead_params)
        authorize @lead
        if @lead.save
          render json: @lead, status: :created
        else
          render json: { errors: @lead.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @lead
        if @lead.update(lead_params)
          render json: @lead
        else
          render json: { errors: @lead.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @lead
        @lead.destroy!
        head :no_content
      end

      private

      def set_lead
        @lead = Lead.find(params[:id])
      end

      def lead_params
        permit_record(Lead, :lead)
      end
    end
  end
end
