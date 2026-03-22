# frozen_string_literal: true

class CreateSettings < ActiveRecord::Migration[8.1]
  DEFAULT_WEIGHTS = {
    "status_paid" => 30,
    "status_contract_signed" => 20,
    "status_contract_sent" => 15,
    "status_kp_agreed" => 10,
    "status_kp_sent" => 5,
    "status_shipped" => 25,
    "status_repeat_sale" => 20,
    "lpr" => 5,
    "assort" => 8,
    "price" => 12,
    "terms" => 10,
    "pay_terms" => 10,
    "sb" => 12,
    "rebate" => 8,
    "contract_signed" => 20,
    "invoice" => 10,
    "next_step" => 15,
    "next_date" => 8,
    "penalty_per_day" => 2,
    "penalty_stuck_status" => 10,
    "scale_coef" => 0.1,
    "avg_check" => 100_000,
    "money_bonus_percent" => 30,
    "abcd_a" => 1.5,
    "abcd_b" => 1.2,
    "abcd_c" => 1.0,
    "abcd_d" => 0.5
  }.freeze

  DEFAULT_SLA_RULES = {
    "max_days_in_status" => 10,
    "max_postpones_before_escalation" => 3,
    "max_days_overdue_before_escalation" => 7,
    "required_comment_after_days" => 10
  }.freeze

  DEFAULT_CLOSE_PROBABILITIES = {
    "Новый лид" => 10,
    "КП отправлено" => 20,
    "Согласие на КП" => 40,
    "Договор отправлен" => 60,
    "Договор подписан" => 70,
    "Счет оплачен" => 100,
    "Отгружено" => 100,
    "Повторная продажа" => 50
  }.freeze

  DEFAULT_NOTIFICATION_SETTINGS = {
    "mop_daily_digest" => true,
    "rop_weekly_digest" => true,
    "escalation_notifications" => true
  }.freeze

  def change
    create_table :settings do |t|
      t.jsonb :weights, null: false, default: DEFAULT_WEIGHTS
      t.jsonb :sla_rules, null: false, default: DEFAULT_SLA_RULES
      t.jsonb :close_probabilities, null: false, default: DEFAULT_CLOSE_PROBABILITIES
      t.jsonb :cross_sell_rules, null: false, default: {}
      t.jsonb :notification_settings, null: false, default: DEFAULT_NOTIFICATION_SETTINGS

      t.timestamps
    end
  end
end
