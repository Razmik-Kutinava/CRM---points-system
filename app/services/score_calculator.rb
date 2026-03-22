# frozen_string_literal: true

# Формула: [SCORING_SPEC.md](../docs/product/SCORING_SPEC.md), веса: nested JSON в settings.weights
class ScoreCalculator
  STATUS_STRING_TO_AASM_KEY = {
    "Новый лид" => "new_lead",
    "КП отправлено" => "kp_sent",
    "Согласие на КП" => "kp_agreed",
    "Договор отправлен" => "contract_sent",
    "Договор подписан" => "contract_signed",
    "Счет оплачен" => "paid",
    "Отгружено" => "shipped",
    "Провал" => "failed"
  }.freeze

  def self.calculate(lead)
    new(lead).calculate
  end

  def initialize(lead)
    @lead = lead
    @setting = Setting.instance
    @w = @setting.weights.deep_stringify_keys
  end

  def calculate
    return 0 if @lead.status.to_s == "Провал"

    base = status_score + approvals_score + planning_bonus
    scale = scale_multiplier
    abcd = abcd_multiplier
    comp = competitor_multiplier

    core = base * scale * abcd * comp

    money = money_bonus
    overdue = overdue_penalty
    stuck = stuck_penalty

    raw = core + money - overdue - stuck
    [raw.round, 0].max
  end

  private

  def status_score
    key = status_key_for_lead
    @w.dig("status_weights", key).to_i
  end

  def status_key_for_lead
    if @lead.respond_to?(:aasm_state) && @lead.aasm_state
      @lead.aasm_state.to_s
    else
      STATUS_STRING_TO_AASM_KEY[@lead.status] || "new_lead"
    end
  end

  def approvals_score
    aw = @w["approval_weights"] || {}
    s = 0
    s += aw["lpr_established"].to_i if @lead.lpr_established
    s += aw["assortment_agreed"].to_i if @lead.assortment_agreed
    s += aw["price_agreed"].to_i if @lead.price_agreed
    s += aw["terms_agreed"].to_i if @lead.terms_agreed
    s += aw["payment_terms_agreed"].to_i if @lead.payment_terms_agreed
    s += aw["security_passed"].to_i if @lead.security_passed
    s += aw["rebate_agreed"].to_i if @lead.rebate_agreed
    s += aw["contract_signed"].to_i if @lead.contract_signed
    s += aw["invoice_issued"].to_i if @lead.invoice_issued
    s
  end

  def planning_bonus
    pw = @w["planning_weights"] || {}
    b = 0
    b += pw["next_step"].to_i if @lead.next_step.present?
    b += pw["next_date"].to_i if @lead.next_date.present?
    b
  end

  def scale_multiplier
    amount = @lead.amount
    return 1.0 if amount.blank? || amount.to_d.zero?

    sc = @w["scale"] || {}
    avg = sc["avg_check"].to_f
    coef = sc["scale_coef"].to_f
    return 1.0 if avg <= 0

    1 + (amount.to_f / avg) * coef
  end

  def abcd_multiplier
    letter = @lead.abcd_classification.to_s.upcase
    ab = @w["abcd"] || {}
    case letter
    when "A" then ab["a"].to_f.nonzero? || 1.5
    when "B" then ab["b"].to_f.nonzero? || 1.2
    when "D" then ab["d"].to_f.nonzero? || 0.5
    else ab["c"].to_f.nonzero? || 1.0
    end
  end

  def competitor_multiplier
    @lead.competitors.present? ? @w.fetch("competitor_multiplier", 0.8).to_f : 1.0
  end

  def money_bonus
    amount = @lead.amount
    paid = @lead.paid_amount
    return 0 if amount.blank? || amount.to_d.zero? || paid.blank?

    paid_f = [paid.to_f, amount.to_f].min
    ratio = paid_f / amount.to_f
    max_pct = @w["money_bonus_percent"].to_i
    (ratio * max_pct).round
  end

  def overdue_penalty
    nd = @lead.next_date
    return 0 if nd.blank? || nd >= Date.current

    days = (Date.current - nd).to_i
    per = (@w["penalties"] || {})["per_day"] || @w["penalty_per_day"]
    days * per.to_i
  end

  def stuck_penalty
    sla = @setting.sla_rules.deep_stringify_keys
    threshold = sla["max_days_in_status"].to_i
    threshold = 10 if threshold.zero?

    days = if @lead.status_changed_at.present?
             (Date.current - @lead.status_changed_at.to_date).to_i
           else
             @lead.days_in_current_status.to_i
           end

    return 0 if days <= threshold

    pen = (@w["penalties"] || {})["stuck_status"]
    pen.to_i
  end
end
