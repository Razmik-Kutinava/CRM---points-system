# frozen_string_literal: true

module ApplicationHelper
  PRIORITY_LABEL_RU = {
    "critical" => "Критический",
    "high" => "Высокий",
    "medium" => "Средний",
    "low" => "Низкий"
  }.freeze

  TASK_STATUS_LABEL_RU = {
    "open" => "Открыта",
    "completed" => "Выполнена",
    "cancelled" => "Отменена"
  }.freeze

  COMMUNICATION_TYPE_LABEL_RU = {
    "call" => "Звонок",
    "meeting" => "Встреча",
    "email" => "Письмо",
    "other" => "Другое"
  }.freeze

  PAPER_TRAIL_EVENT_LABEL_RU = {
    "create" => "Создание",
    "update" => "Изменение",
    "destroy" => "Удаление"
  }.freeze

  # Подписи полей лида в истории версий (англ. ключи из PaperTrail)
  LEAD_VERSION_FIELD_LABEL_RU = {
    "status" => "Статус",
    "amount" => "Сумма",
    "paid_amount" => "Оплачено",
    "score" => "Балл",
    "priority" => "Приоритет",
    "next_step" => "Следующий шаг",
    "next_date" => "Дата шага",
    "responsible_id" => "Ответственный",
    "expected_payment_date" => "Ожидаемая оплата",
    "actual_payment_date" => "Дата оплаты",
    "lpr" => "ЛПР",
    "company" => "Компания",
    "updated_at" => "Обновлено",
    "created_at" => "Создано"
  }.freeze

  def priority_label_ru(priority)
    PRIORITY_LABEL_RU[priority.to_s] || priority.to_s
  end

  def task_status_label_ru(status)
    TASK_STATUS_LABEL_RU[status.to_s] || status.to_s
  end

  def communication_type_label_ru(type)
    COMMUNICATION_TYPE_LABEL_RU[type.to_s] || type.to_s
  end

  def paper_trail_event_label_ru(event)
    PAPER_TRAIL_EVENT_LABEL_RU[event.to_s] || event.to_s
  end

  def lead_version_field_label_ru(key)
    LEAD_VERSION_FIELD_LABEL_RU[key.to_s] || key.to_s
  end

  def priority_dot_class(priority)
    case priority.to_s
    when "critical" then "bg-red-500"
    when "high" then "bg-yellow-500"
    when "medium" then "bg-emerald-500"
    else "bg-slate-500"
    end
  end

  def next_date_cell_class(date)
    return "text-slate-500" if date.blank?

    if date < Date.current - 7
      "text-red-400 font-medium"
    elsif date < Date.current
      "text-yellow-400"
    else
      "text-slate-200"
    end
  end

  def lead_status_options
    Lead::AASM_STATE_TO_DB.values
  end

  def crm_input_classes
    "w-full rounded border border-slate-600 bg-slate-900 px-3 py-2 text-sm text-slate-100 " \
      "focus:border-yellow-500 focus:outline-none focus:ring-1 focus:ring-yellow-500"
  end

  # Карточка «Горячие лиды» — визуальный ранг 1…3 (пьедестал без крика).
  def score_hot_lead_card_classes(rank)
    case rank
    when 1
      # Явная светлая рамка как у 2–3 места + золотое кольцо (иначе «лидер» сливался с фоном).
      "relative block overflow-hidden rounded-xl border border-slate-400/45 bg-gradient-to-br from-slate-800 " \
        "via-slate-800 to-amber-950/35 p-4 shadow-lg shadow-amber-950/30 ring-2 ring-amber-400/55 " \
        "transition hover:border-slate-300/55 hover:ring-amber-400/75"
    when 2
      "relative block rounded-xl border border-slate-400/35 bg-slate-800/95 p-4 shadow-md " \
        "ring-1 ring-slate-300/10 transition hover:border-slate-400/55 hover:ring-slate-400/20"
    when 3
      "relative block rounded-xl border border-orange-950/60 bg-gradient-to-br from-slate-800 " \
        "to-slate-950 p-4 shadow-md ring-1 ring-amber-900/35 transition hover:border-amber-800/50"
    else
      "block rounded-lg border border-slate-700 bg-slate-800 p-4 hover:border-yellow-600"
    end
  end

  def score_hot_lead_rank_badge_classes(rank)
    case rank
    when 1
      "flex h-8 w-8 items-center justify-center rounded-full bg-amber-500/20 text-xs font-bold " \
        "text-amber-200 ring-2 ring-amber-400/50"
    when 2
      "flex h-8 w-8 items-center justify-center rounded-full bg-slate-600/40 text-xs font-bold " \
        "text-slate-100 ring-1 ring-slate-400/40"
    when 3
      "flex h-8 w-8 items-center justify-center rounded-full bg-orange-950/50 text-xs font-bold " \
        "text-amber-100 ring-1 ring-orange-800/50"
    else
      "hidden"
    end
  end

  def score_hot_lead_value_classes(rank)
    case rank
    when 1
      "text-3xl font-bold tabular-nums tracking-tight text-amber-100"
    when 2
      "text-2xl font-bold tabular-nums text-slate-50"
    when 3
      "text-2xl font-bold tabular-nums text-amber-50/95"
    else
      "text-lg font-semibold tabular-nums text-yellow-400"
    end
  end

  # Таблица лидов / компактный бейдж балла по приоритету.
  def score_pill_classes(lead)
    base = "inline-flex min-w-[2.75rem] justify-center rounded-lg px-2.5 py-1 text-sm font-semibold tabular-nums ring-1"
    case lead.priority.to_s
    when "critical"
      "#{base} bg-red-950/50 text-red-100 ring-red-500/35"
    when "high"
      "#{base} bg-amber-950/45 text-amber-100 ring-amber-500/40"
    when "medium"
      "#{base} bg-emerald-950/40 text-emerald-100 ring-emerald-500/30"
    else
      "#{base} bg-slate-900/90 text-slate-200 ring-slate-600/50"
    end
  end
end
