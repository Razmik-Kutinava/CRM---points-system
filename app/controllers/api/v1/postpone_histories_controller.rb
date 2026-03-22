# frozen_string_literal: true

module Api
  module V1
    class PostponeHistoriesController < BaseController
      before_action :set_postpone_history, only: %i[show update destroy]

      def index
        @postpone_histories = policy_scope(PostponeHistory)
        authorize PostponeHistory
        render json: @postpone_histories
      end

      def show
        authorize @postpone_history
        render json: @postpone_history
      end

      def create
        @postpone_history = PostponeHistory.new(postpone_history_params)
        authorize @postpone_history
        if @postpone_history.save
          render json: @postpone_history, status: :created
        else
          render json: { errors: @postpone_history.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @postpone_history
        if @postpone_history.update(postpone_history_params)
          render json: @postpone_history
        else
          render json: { errors: @postpone_history.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @postpone_history
        @postpone_history.destroy!
        head :no_content
      end

      private

      def set_postpone_history
        @postpone_history = PostponeHistory.find(params[:id])
      end

      def postpone_history_params
        permit_record(PostponeHistory, :postpone_history)
      end
    end
  end
end
