# frozen_string_literal: true

class TasksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_task, only: %i[show edit update destroy complete]

  def index
    authorize Task
    @tasks = policy_scope(Task).includes(:lead, :assigned_to, :created_by).order(deadline: :asc,
                                                                                  created_at: :desc)
  end

  def show
    authorize @task
  end

  def new
    @task = Task.new(created_by: current_user, lead_id: params[:lead_id].presence)
    authorize @task
    @assignees = User.where(role: :mop).order(:name)
    @leads = policy_scope(Lead).active_pipeline.order(:company).limit(500)
  end

  def create
    @task = Task.new(task_params.merge(created_by: current_user))
    authorize @task
    if @task.save
      redirect_to tasks_path, notice: "Задача создана"
    else
      @assignees = User.where(role: :mop).order(:name)
      @leads = policy_scope(Lead).active_pipeline.order(:company).limit(500)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @task
    @assignees = User.where(role: :mop).order(:name)
    @leads = policy_scope(Lead).active_pipeline.order(:company).limit(500)
  end

  def update
    authorize @task
    if @task.update(task_params)
      redirect_to tasks_path, notice: "Сохранено"
    else
      @assignees = User.where(role: :mop).order(:name)
      @leads = policy_scope(Lead).active_pipeline.order(:company).limit(500)
      render :edit, status: :unprocessable_entity
    end
  end

  def complete
    authorize @task, :complete?
    if @task.update(status: "completed", completed_at: Time.current,
                    completion_comment: params[:completion_comment].presence)
      redirect_to tasks_path, notice: "Задача выполнена"
    else
      redirect_to tasks_path, alert: @task.errors.full_messages.join(", ")
    end
  end

  def destroy
    authorize @task
    @task.destroy!
    redirect_to tasks_path, notice: "Задача удалена"
  end

  private

  def set_task
    @task = policy_scope(Task).find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :deadline, :assigned_to_id, :lead_id, :priority, :status)
  end
end
