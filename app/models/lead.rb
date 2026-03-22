# frozen_string_literal: true

class Lead < ApplicationRecord
  include LeadStateMachine

  has_paper_trail only: %i[
    status amount paid_amount expected_payment_date actual_payment_date
    responsible_id next_date next_step score priority
  ]

  belongs_to :responsible, class_name: "User", inverse_of: :assigned_leads
  belongs_to :original_lead, class_name: "Lead", optional: true, inverse_of: :repeat_sales

  has_many :repeat_sales, class_name: "Lead", foreign_key: :original_lead_id, inverse_of: :original_lead,
                          dependent: :nullify
  # Таблица lead_histories сохранена для совместимости; аудит изменений полей — PaperTrail (versions).
  has_many :lead_histories, dependent: :destroy
  has_many :tasks, dependent: :destroy
  has_many :postpone_histories, dependent: :destroy
  has_many :communication_logs, dependent: :destroy
  has_many :notifications, dependent: :destroy

  # Лиды в работе (не закрытые сделки) — для метрик дашборда и списков.
  CLOSED_STATUSES = %w[Провал Счет оплачен Отгружено].freeze

  scope :active_pipeline, -> { where.not(status: CLOSED_STATUSES) }

  enum :failure_reason, {
    price: "price",
    terms: "terms",
    competitor: "competitor",
    budget: "budget",
    other: "other"
  }, validate: { allow_nil: true }

  validates :company, :lpr, :amount, :status, presence: true
  validate :validate_status_requirements

  before_save :refresh_status_changed_at

  after_save :apply_calculated_score

  def self.priority_label_for_score(value)
    v = value.to_i
    case v
    when 130.. then "critical"
    when 70..129 then "high"
    when 30..69 then "medium"
    else "low"
    end
  end

  private

  def refresh_status_changed_at
    self.status_changed_at = Time.current if will_save_change_to_status?
  end

  def apply_calculated_score
    new_score = ScoreCalculator.calculate(self)
    pr = self.class.priority_label_for_score(new_score)
    return if new_score == score && pr == priority

    update_columns(score: new_score, priority: pr, updated_at: Time.current)
  end

  def validate_status_requirements
    case status
    when "Договор подписан"
      errors.add(:expected_payment_date, :blank) if expected_payment_date.blank?
    when "Счет оплачен"
      if paid_amount.blank? || paid_amount.to_d <= 0
        errors.add(:paid_amount, :greater_than, count: 0)
      end
      errors.add(:actual_payment_date, :blank) if actual_payment_date.blank?
    when "Провал"
      errors.add(:failure_reason, :blank) if failure_reason.blank?
    end
  end
end
