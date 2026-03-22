# frozen_string_literal: true

module Api
  module V1
    class TasksController < BaseController
      before_action :set_task, only: %i[show update destroy complete]

      def index
        @tasks = policy_scope(Task)
        authorize Task
        render json: @tasks
      end

      def show
        authorize @task
        render json: @task
      end

      def create
        @task = Task.new(task_params)
        authorize @task
        if @task.save
          render json: @task, status: :created
        else
          render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @task
        if @task.update(task_params)
          render json: @task
        else
          render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def complete
        authorize @task, :complete?
        if @task.update(status: "completed", completed_at: Time.current,
                        completion_comment: params[:completion_comment])
          render json: @task
        else
          render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @task
        @task.destroy!
        head :no_content
      end

      private

      def set_task
        @task = policy_scope(Task).find(params[:id])
      end

      def task_params
        permit_record(Task, :task)
      end
    end
  end
end
