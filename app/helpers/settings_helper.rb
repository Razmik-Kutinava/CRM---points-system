# frozen_string_literal: true

module SettingsHelper
  WEIGHT_FIELDS = {
    "sb" => "Средний балл (sb)",
    "lpr" => "ЛПР",
    "price" => "Цена",
    "terms" => "Условия",
    "abcd_a" => "ABCD — A",
    "abcd_b" => "ABCD — B",
    "abcd_c" => "ABCD — C",
    "abcd_d" => "ABCD — D",
    "assort" => "Ассортимент",
    "rebate" => "Скидка / rebate",
    "invoice" => "Счёт",
    "avg_check" => "Средний чек (₽)",
    "next_date" => "Дата следующего шага",
    "next_step" => "Следующий шаг (текст)",
    "pay_terms" => "Условия оплаты",
    "scale_coef" => "Коэф. масштаба",
    "status_paid" => "Вес статуса «Счёт оплачен»",
    "status_kp_sent" => "Вес «КП отправлено»",
    "status_shipped" => "Вес «Отгружено»",
    "contract_signed" => "Договор подписан (флаг)",
    "penalty_per_day" => "Штраф за день просрочки",
    "status_kp_agreed" => "Вес «Согласие на КП»",
    "status_repeat_sale" => "Повторная продажа",
    "money_bonus_percent" => "Бонус от суммы (%)",
    "penalty_stuck_status" => "Штраф «застрял в статусе»",
    "status_contract_sent" => "Вес «Договор отправлен»",
    "status_contract_signed" => "Вес «Договор подписан»"
  }.freeze

  SLA_FIELDS = {
    "max_days_in_status" => "Макс. дней в статусе",
    "required_comment_after_days" => "Комментарий обязателен после (дней)",
    "max_postpones_before_escalation" => "Переносов до эскалации",
    "max_days_overdue_before_escalation" => "Дней просрочки до эскалации"
  }.freeze

  NOTIFICATION_FIELDS = {
    "mop_daily_digest" => "Ежедневная сводка МОП",
    "rop_weekly_digest" => "Еженедельная сводка РОП",
    "escalation_notifications" => "Уведомления об эскалациях"
  }.freeze

  CLOSE_PROBABILITY_LABELS = {
    "Новый лид" => "Новый лид",
    "КП отправлено" => "КП отправлено",
    "Согласие на КП" => "Согласие на КП",
    "Договор отправлен" => "Договор отправлен",
    "Договор подписан" => "Договор подписан",
    "Счет оплачен" => "Счёт оплачен",
    "Отгружено" => "Отгружено",
    "Повторная продажа" => "Повторная продажа"
  }.freeze

  def setting_weight_value(setting, key)
    w = setting.weights || {}
    w[key] || w[key.to_s] || w[key.to_sym]
  end

  def setting_sla_value(setting, key)
    h = setting.sla_rules || {}
    h[key] || h[key.to_s] || h[key.to_sym]
  end

  def setting_notification_value(setting, key)
    h = setting.notification_settings || {}
    v = h[key] || h[key.to_s] || h[key.to_sym]
    ActiveModel::Type::Boolean.new.cast(v)
  end

  def setting_close_prob_value(setting, key)
    h = setting.close_probabilities || {}
    h[key] || h[key.to_s] || h[key.to_sym]
  end
end
