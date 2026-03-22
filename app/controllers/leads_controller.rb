# frozen_string_literal: true

class LeadsController < ApplicationController
  include LeadPermittedParams

  before_action :authenticate_user!
  before_action :set_lead, only: %i[show edit update destroy take]

  def index
    authorize Lead
    @leads = apply_filters(policy_scope(Lead)).order(updated_at: :desc)
    @mops = User.where(role: :mop).order(:name) if current_user.rop?
  end

  def show
    authorize @lead
    @versions = @lead.versions.order(created_at: :desc).limit(50)
    @communication_logs = @lead.communication_logs.order(occurred_at: :desc, created_at: :desc).limit(50)
    @postpone_histories = @lead.postpone_histories.order(created_at: :desc).limit(50)
    @tasks = @lead.tasks.includes(:assigned_to).order(deadline: :asc, created_at: :desc)
  end

  def new
    @lead = Lead.new
    @lead.responsible_id = current_user.id if current_user.mop?
    authorize @lead
    @mops = User.where(role: :mop).order(:name) if current_user.rop?
  end

  def create
    @lead = Lead.new(lead_params)
    @lead.responsible_id = current_user.id if current_user.mop?
    authorize @lead
    if @lead.save
      redirect_to @lead, notice: "Лид создан"
    else
      @mops = User.where(role: :mop).order(:name) if current_user.rop?
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @lead
    @mops = User.where(role: :mop).order(:name) if current_user.rop?
  end

  def update
    authorize @lead
    if @lead.update(lead_params)
      redirect_to @lead, notice: "Сохранено"
    else
      @mops = User.where(role: :mop).order(:name) if current_user.rop?
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @lead
    @lead.destroy!
    redirect_to leads_path, notice: "Лид удалён"
  end

  def take
    authorize @lead, :take?
    @lead.update!(responsible_id: current_user.id)
    redirect_to @lead, notice: "Ответственный назначен на вас"
  end

  private

  def set_lead
    @lead = policy_scope(Lead).find(params[:id])
  end

  def lead_params
    filter_lead_params_for_role(params.require(:lead).permit(*lead_column_permits))
  end

  def apply_filters(scope)
    q = params[:q].to_s.strip
    if q.length >= 2
      scope = scope.where("company ILIKE ? OR lpr ILIKE ?", "%#{ActiveRecord::Base.sanitize_sql_like(q)}%",
                          "%#{ActiveRecord::Base.sanitize_sql_like(q)}%")
    end
    scope = scope.where(status: params[:status]) if params[:status].present?
    scope = scope.where(priority: params[:priority]) if params[:priority].present?
    if current_user.rop? && params[:responsible_id].present?
      scope = scope.where(responsible_id: params[:responsible_id])
    end
    scope = scope.where("next_date < ?", Date.current) if params[:overdue] == "1"
    scope
  end
end
