# frozen_string_literal: true

class CommunicationLogsController < ApplicationController
  before_action :authenticate_user!

  def create
    @lead = policy_scope(Lead).find(params[:lead_id])
    @log = @lead.communication_logs.build(communication_log_params.merge(user: current_user))
    authorize @log
    if @log.save
      redirect_to @lead, notice: "Запись в timeline добавлена"
    else
      redirect_to @lead, alert: @log.errors.full_messages.join(", ")
    end
  end

  private

  def communication_log_params
    params.require(:communication_log).permit(:communication_type, :content, :occurred_at)
  end
end
