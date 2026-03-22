# frozen_string_literal: true

class DashboardController < ApplicationController
  before_action :authenticate_user!

  def show
    authorize Lead, :index?
    if current_user.rop?
      load_rop_dashboard
    else
      load_mop_dashboard
    end
  end

  private

  def load_mop_dashboard
    leads = policy_scope(Lead)
    @top_leads = leads.order(score: :desc).limit(3)

    overdue = leads.active_pipeline.where.not(next_date: nil).where("next_date < ?", Date.current - 7.days)
    low_score = leads.active_pipeline.where("score < ?", 30)
    @critical_leads = overdue.or(low_score).distinct.limit(30)

    active = leads.active_pipeline
    @active_count = active.count
    @pipeline_sum = active.sum(:amount)
    @avg_score = active.average(:score)&.round(1) || 0
    overdue_cnt = active.where.not(next_date: nil).where("next_date < ?", Date.current).count
    @overdue_pct = active.count.positive? ? (overdue_cnt * 100.0 / active.count).round(1) : 0

    @recent_tasks = policy_scope(Task).order(updated_at: :desc).limit(5)
  end

  def load_rop_dashboard
    leads = policy_scope(Lead)
    @month_revenue = leads.where(actual_payment_date: Date.current.all_month).sum(:paid_amount)
    @active_leads_total = leads.active_pipeline.count

    optimistic = leads.active_pipeline.sum(Arel.sql("amount * close_probability / 100.0"))
    realistic = optimistic * 0.85
    @forecast_optimistic = optimistic
    @forecast_realistic = realistic

    esc_postpones = leads.where("postpone_count >= ?", 3)
    esc_overdue = leads.where.not(next_date: nil).where("next_date < ?", Date.current - 7.days)
    @escalations = esc_postpones.or(esc_overdue).distinct.includes(:responsible).limit(30)

    @mop_rows = User.where(role: :mop).order(:name).map { |u| mop_metrics(u) }

    counts = leads.active_pipeline.group(:status).count
    sums = leads.active_pipeline.group(:status).sum(:amount)
    @status_breakdown = counts.map do |st, cnt|
      prob = leads.active_pipeline.where(status: st).average(:close_probability).to_d
      amt = sums[st].to_d
      { status: st, count: cnt, amount: amt, expected: (amt * (prob / 100)).round(2) }
    end
  end

  def mop_metrics(user)
    ls = user.assigned_leads
    active = ls.active_pipeline
    cnt = active.count
    sum_amt = active.sum(:amount)
    avg_s = active.average(:score)&.round(1) || 0
    overdue_cnt = active.where.not(next_date: nil).where("next_date < ?", Date.current).count
    overdue_pct = cnt.positive? ? (overdue_cnt * 100.0 / cnt).round(1) : 0
    no_step_cnt = active.where(next_step: [nil, ""]).count
    no_step_pct = cnt.positive? ? (no_step_cnt * 100.0 / cnt).round(1) : 0

    r1 = active.where("score < ?", 30)
    r2 = active.where.not(next_date: nil).where("next_date < ?", Date.current - 7.days)
    risk_sum = r1.or(r2).distinct.sum(:amount)

    {
      user: user,
      active_count: cnt,
      pipeline: sum_amt,
      avg_score: avg_s,
      overdue_pct: overdue_pct,
      no_step_pct: no_step_pct,
      risk_sum: risk_sum
    }
  end
end
