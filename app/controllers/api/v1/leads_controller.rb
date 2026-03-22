# frozen_string_literal: true

module Api
  module V1
    class LeadsController < BaseController
      include LeadPermittedParams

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
        @lead.responsible_id = current_user.id if current_user.mop?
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
        @lead = policy_scope(Lead).find(params[:id])
      end

      def lead_params
        raw = permit_record(Lead, :lead)
        filter_lead_params_for_role(raw)
      end
    end
  end
end
