# Структура базы данных CRM Софт Альянс

**Канон статусов MVP v1.0** — русские строки, список как в [LEAD_LIFECYCLE.md](./LEAD_LIFECYCLE.md) (без «Повторная продажа» в пользовательской воронке MVP).  
**Архитектурные решения по коду и данным** — [ADR.md](./ADR.md).

## Связи между таблицами

```
users (1) ----< (∞) leads [responsible_id]
users (1) ----< (∞) tasks [assigned_to_id]
users (1) ----< (∞) tasks [created_by_id]
users (1) ----< (∞) lead_histories [user_id]
users (1) ----< (∞) postpone_histories [user_id]
users (1) ----< (∞) communication_logs [user_id]
users (1) ----< (∞) notifications [user_id]

leads (1) ----< (∞) lead_histories [lead_id]
leads (1) ----< (∞) tasks [lead_id] (опционально)
leads (1) ----< (∞) postpone_histories [lead_id]
leads (1) ----< (∞) communication_logs [lead_id]
leads (1) ----< (∞) notifications [lead_id] (опционально)
leads (1) ----< (∞) leads [original_lead_id] (повторные продажи)

tasks (1) ----< (∞) notifications [task_id] (опционально)

settings - синглтон (всегда 1 запись)
```

## Детальное описание таблиц

### 1. USERS (пользователи)
**Назначение:** МОПы (менеджеры) и РОПы (руководители)

**Ключевые поля:**
- role: 0 = МОП, 1 = РОП
- monthly_revenue_plan: план по выручке на месяц
- active_leads_count: кеш количества активных лидов

**Devise поля:** для авторизации (email, encrypted_password, tokens)

**Связи:**
- has_many leads (как responsible)
- has_many created_tasks
- has_many assigned_tasks
- has_many lead_histories
- has_many notifications

---

### 2. LEADS (лиды/сделки) - ОСНОВНАЯ ТАБЛИЦА
**Назначение:** все сделки с клиентами

**Блок 1: Базовая информация**
- company (обязательно)
- lpr (обязательно)
- amount (обязательно)
- status — **строка на русском**; для MVP:  
  `Новый лид`, `КП отправлено`, `Согласие на КП`, `Договор отправлен`, `Договор подписан`, `Счет оплачен`, `Отгружено`, `Провал`  
  (значение «Повторная продажа» и др. — вне MVP; колонка может содержать только перечисленные значения в проде через валидацию)
- responsible_id → users

**Блок 2: Планирование**
- next_step: текст следующего действия
- next_date: дата следующего действия

**Блок 3: Деньги**
- paid_amount: сколько оплачено
- expected_payment_date: когда ожидаем оплату (обязательно при "Договор подписан")
- actual_payment_date: когда реально оплатили

**Блок 4: Апрувы (9 boolean полей)**
- lpr_established: установлен ЛПР
- assortment_agreed: согласован ассортимент
- price_agreed: согласована цена
- terms_agreed: согласованы сроки
- payment_terms_agreed: согласованы условия оплаты
- security_passed: прошли СБ
- rebate_agreed: согласован рибейт
- contract_signed: подписан договор
- invoice_issued: выставлен счет

**Блок 5: Документы (5 boolean полей)**
- presentation_sent: презентация отправлена
- kp_sent: КП отправлено
- contract_sent: договор отправлен
- contract_signed_doc: договор подписан (документ)
- license_shipped: лицензия отгружена

**Блок 6: Кешированные баллы**
- score: итоговые баллы (пересчитываются при каждом изменении)
- priority: critical / high / medium / low

**Блок 7: Метрики контроля**
- postpone_count: количество переносов даты (**инкремент автоматически** при переносе `next_date` на более позднюю — см. ADR)
- days_in_current_status: дней в статусе (можно **хранить** или вычислять из `status_changed_at` — см. ADR)
- status_changed_at: когда последний раз менялся статус
- last_activity_at: последняя активность

**Блок 8: Дополнительные поля**
- abcd_classification: A/B/C/D (влияет на множитель баллов)
- competitors: кто еще на тендере
- source: откуда пришел лид (холодный обзвон, входящий, рекомендация)
- failure_reason: причина провала (обязательно при статусе «Провал»); в коде MVP — **enum** со строковыми значениями в БД: `price`, `terms`, `competitor`, `budget`, `other`
- kpi_text: KPI сделки
- what_we_deliver: что поставляем
- bitrix_link: ссылка на Bitrix
- budget_period: бюджетный период клиента (Q1/Q2/конец года)

**Блок 9: Повторные продажи**
- is_repeat_sale: это повторная продажа?
- original_lead_id → leads (ссылка на первоначальную сделку)

**Блок 10: Deal cycle**
- deal_created_date: дата создания сделки
- deal_closed_date: дата закрытия
- deal_cycle_days: сколько дней от создания до закрытия
- close_probability: вероятность закрытия в % (от 10 до 100)

**Связи:**
- belongs_to responsible (User)
- belongs_to original_lead (Lead, optional)
- has_many repeat_sales (Lead)
- has_many lead_histories
- has_many tasks
- has_many postpone_histories
- has_many communication_logs
- has_many notifications

---

### 3. SETTINGS (настройки) - СИНГЛТОН
**Назначение:** все настраиваемые параметры системы (всегда 1 запись)

**weights (JSONB):** веса для расчёта баллов — **вложенная** структура после миграции `RestructureSettingsWeightsToNested`. Пример:
```json
{
  "status_weights": { "new_lead": 0, "kp_sent": 5, "paid": 30, "failed": 0 },
  "approval_weights": { "lpr_established": 5, "price_agreed": 12 },
  "planning_weights": { "next_step": 15, "next_date": 8 },
  "scale": { "avg_check": 100000, "scale_coef": 0.1 },
  "abcd": { "a": 1.5, "b": 1.2, "c": 1.0, "d": 0.5 },
  "penalties": { "per_day": 2, "stuck_status": 10 },
  "money_bonus_percent": 30,
  "competitor_multiplier": 0.8
}
```
Чтение в коде: `ScoreCalculator`, `Setting.instance.weights`. Полная семантика — [SCORING_SPEC.md](./SCORING_SPEC.md), [../technical/SCORE_CALCULATOR.md](../technical/SCORE_CALCULATOR.md).

**sla_rules (JSONB):** правила SLA
```json
{
  "max_days_in_status": 10,
  "max_postpones_before_escalation": 3,
  "max_days_overdue_before_escalation": 7,
  "required_comment_after_days": 10
}
```

**close_probabilities (JSONB):** вероятности закрытия по статусам
```json
{
  "Новый лид": 10,
  "КП отправлено": 20,
  "Договор подписан": 70,
  "Счет оплачен": 100
}
```

**cross_sell_rules (JSONB):** правила кросс-селла
```json
{
  "ManageEngine Log360": ["AD360", "ADAudit Plus"],
  ...
}
```

**notification_settings (JSONB):** настройки уведомлений

---

### 4. VERSIONS (PaperTrail, аудит полей лида)
**Назначение:** версии изменений модели `Lead` (и при необходимости других моделей). Таблица `versions` создаётся гемом `paper_trail`; для `Lead` используется `only:` на критичные поля — см. [ADR.md](./ADR.md). `whodunnit` заполняется из `current_user.id` в запросах с аутентификацией.

---

### 5. LEAD_HISTORIES (бизнес-события)
**Назначение:** события вроде переносов, эскалаций, комментариев к изменениям — **не** дублирует те же атрибуты, что уже ведёт PaperTrail для карточки лида.

**Связь с аудитом:** см. [ADR.md](./ADR.md) ADR-004.

**Поля:**
- lead_id → leads
- user_id → users (кто изменил)
- event_type: created / updated / status_changed / postponed / commented
- field_name: какое поле изменилось
- old_value: старое значение
- new_value: новое значение
- comment: комментарий пользователя
- ip_address: IP адрес
- user_agent: браузер

**Индексы:** по lead_id + created_at, user_id + created_at, event_type

---

### 6. TASKS (задачи)
**Назначение:** задачи от РОПа для МОПов

**Поля:**
- lead_id → leads (опционально, может быть задача без лида)
- assigned_to_id → users (кому назначена)
- created_by_id → users (кто создал)
- title: название
- description: описание
- deadline: дедлайн
- status: open / in_progress / completed / cancelled
- priority: 1 (low) / 2 (medium) / 3 (high) / 4 (critical)
- completed_at: когда выполнена
- completion_comment: комментарий при выполнении

**Связи:**
- belongs_to lead (optional)
- belongs_to assigned_to (User)
- belongs_to created_by (User)
- has_many notifications

---

### 7. POSTPONE_HISTORIES (история переносов)
**Назначение:** отдельная таблица для отслеживания переносов дат (для эскалаций)

**Поля:**
- lead_id → leads
- user_id → users (кто перенес)
- old_date: старая дата
- new_date: новая дата
- reason: причина переноса
- postpone_number: 1, 2, 3... (порядковый номер переноса)

**Индексы:** по lead_id + created_at

---

### 8. COMMUNICATION_LOGS (timeline коммуникаций)
**Назначение:** логирование всех взаимодействий с клиентом

**Поля:**
- lead_id → leads
- user_id → users (кто совершил действие)
- communication_type: call / meeting / email / comment
- content: текст коммуникации
- occurred_at: когда произошло
- duration_minutes: длительность (для звонков/встреч)
- email_subject, email_from, email_to: для типа email

**Кнопки в интерфейсе:**
- "Позвонил" → создает запись type=call
- "Встретился" → создает запись type=meeting
- "Отправил email" → создает запись type=email

---

### 9. NOTIFICATIONS (уведомления)
**Назначение:** внутрисистемные уведомления для пользователей

**Поля:**
- user_id → users (кому)
- lead_id → leads (опционально)
- task_id → tasks (опционально)
- notification_type: overdue / escalation / task_assigned / low_activity
- title: заголовок
- message: текст
- priority: low / medium / high / critical
- read: прочитано?
- read_at: когда прочитано
- metadata (JSONB): дополнительные данные

**Типы уведомлений:**
- **overdue:** просрочка даты следующего шага
- **escalation:** эскалация (3 переноса, просрочка >7 дней, застревание)
- **task_assigned:** новая задача от РОПа
- **low_activity:** низкая активность МОПа (для РОПа)

---

## Формула расчета score (в коде модели Lead)

```
1. Базовые баллы:
   status_weight + sum(approvals_weights) + next_step_bonus + next_date_bonus

2. Масштабный множитель:
   scale_multiplier = 1 + (amount / avg_check) × scale_coef

3. ABCD множитель:
   abcd_multiplier = abcd_a (1.5) | abcd_b (1.2) | abcd_c (1.0) | abcd_d (0.5)

4. Бонус за деньги:
   money_bonus = (paid_amount / amount) × money_bonus_percent

5. Штрафы:
   penalty = days_overdue × penalty_per_day + stuck_penalty

6. Итого:
   score = (базовые × scale_multiplier × abcd_multiplier) + money_bonus - penalty
```

---

## Индексы для производительности

**Критичные индексы:**
- leads(responsible_id, status) - для МОП фильтрации
- leads(score, priority) - для сортировки
- leads(next_date) - для поиска просрочек
- lead_histories(lead_id, created_at) - для timeline
- notifications(user_id, read) - для непрочитанных

---

## Constraints и валидации

**На уровне БД:**
- NOT NULL для обязательных полей (company, lpr, amount, status)
- FOREIGN KEY с ON DELETE CASCADE для зависимых таблиц
- UNIQUE на email в users

**На уровне модели (Rails):**
- expected_payment_date обязательна при статусе "Договор подписан"
- paid_amount > 0 обязательна при статусах "Счет оплачен" и "Отгружено"
- failure_reason обязательна при статусе "Провал"

---

## Размер данных (оценка)

При 1000 активных лидов + 3000 закрытых:
- leads: ~4000 записей × 2KB = 8MB
- lead_histories: ~50000 записей × 1KB = 50MB
- communication_logs: ~10000 записей × 0.5KB = 5MB
- postpone_histories: ~3000 записей × 0.3KB = 1MB
- tasks: ~500 записей × 0.5KB = 0.25MB
- notifications: ~5000 записей × 0.5KB = 2.5MB

**Итого:** ~67MB данных (без индексов)
**С индексами:** ~150-200MB

**Рост:** ~20-30MB в месяц при активной работе 5 МОПов
