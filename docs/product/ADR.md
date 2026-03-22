# ADR — архитектурные решения CRM «Софт Альянс» (MVP v1.0)

**Статус:** принято для старта разработки кода  
**Связь:** [LEAD_LIFECYCLE.md](./LEAD_LIFECYCLE.md), [SCORING_SPEC.md](./SCORING_SPEC.md), [PERMISSIONS_MATRIX.md](./PERMISSIONS_MATRIX.md)

---

## ADR-001: Статусы лида в БД

**Решение:** колонка `leads.status` — **строки на русском**, значения из [LEAD_LIFECYCLE.md](./LEAD_LIFECYCLE.md) (без «Повторная продажа» в активной воронке MVP).

**AASM:** имена состояний в коде — **латиница** (`new_lead`, `kp_sent`, …); в колонке `leads.status` хранятся **русские строки**. Соответствие реализовано в `LeadStateMachine` (чтение/запись БД ↔ символы AASM).

---

## ADR-002: Веса скоринга (`settings.weights`)

**Решение:** **вложенный** JSONB `weights`: `status_weights`, `approval_weights`, `planning_weights`, объекты `scale`, `abcd`, `penalties`, плюс `money_bonus_percent`, `competitor_multiplier`. Ключи в `status_weights` — **имена состояний AASM** (`new_lead`, `kp_sent`, …). Старые плоские ключи из первой миграции конвертируются миграцией `RestructureSettingsWeightsToNested`.

Чтение в коде: `Setting.instance.weights.dig("status_weights", "paid")` и т.д. (см. `ScoreCalculator`).

---

## ADR-003: Расчёт баллов

**Решение:** сервис `app/services/score_calculator.rb`, метод `.calculate(lead)` → **Integer** `score`, затем обновление `priority` по порогам из SCORING_SPEC.

**Триггер:** `after_save` на `Lead` (синхронно), **без Sidekiq** в MVP.

---

## ADR-004: Аудит изменений

**Решение:** гем **PaperTrail** для модели `Lead`, опция **`only:`** перечень критичных полей (статус, суммы, даты, ответственный, ключевые boolean), чтобы не раздувать `versions`.

Таблица `lead_histories` остаётся в схеме для **бизнес-событий** (переносы, эскалации и т.п., по мере реализации). **Канон для полей карточки лида:** история изменений атрибутов — **PaperTrail** (`versions`), без дублирования тех же полей в `lead_histories`.

---

## ADR-005: Валидации по статусам

**Решение:** `validate :status_required_fields` (или цепочка условий) по русским значениям `status`:

- «Договор подписан» → `expected_payment_date` обязателен  
- «Счет оплачен» → `paid_amount > 0`, `actual_payment_date`  
- «Провал» → `failure_reason` обязателен  

---

## ADR-006: `failure_reason`

**Решение:** в модели Rails **`enum`** со строками в БД: `price`, `terms`, `competitor`, `budget`, `other`, без отдельного PG ENUM в MVP.

---

## ADR-007: Переносы дат и `postpone_count`

**Решение:** при изменении `next_date` на **более позднюю** дату — инкремент `postpone_count`, запись в `postpone_histories`. Причина: **обязательна с 3-го переноса**; 1–2-й — опционально (как в продуктовом уточнении).

---

## ADR-008: `days_in_current_status`

**Решение:** вычислять при расчёте штрафа: **`(Date.current - status_changed_at.to_date).to_i`** (или синхронизировать колонку в `before_save`, если нужна сортировка в SQL — по задаче производительности).

---

## ADR-009: Эскалации и уведомления

**Решение:** сервис `EscalationService` (или методы в существующем слое), вызов после сохранения лида при изменении дат/счётчика переносов.

**Уведомления MVP:** (1) эскалации РОПу: ≥3 переносов, просрочка `next_date` >7 дней; (2) напоминание МОПу за 1 день до `next_date`. Запись в `notifications`.

---

## ADR-010: Авторизация

**Решение:** Pundit по [PERMISSIONS_MATRIX.md](./PERMISSIONS_MATRIX.md): `LeadPolicy` с `Scope`, `change_responsible?`, запрет смены `responsible_id` для МОПа на уровне strong params + политика.

---

## ADR-011: Seeds и окружение

**Решение:** `db/seeds.rb` — 1 РОП, 3 МОПа, 20 лидов, одна строка `settings` с дефолтными весами.

**Docker:** в репозитории есть `Dockerfile` и `docker-compose.yml` (PostgreSQL для локальной разработки). `.env.example` — переменные БД и `PT_SILENCE_AR_COMPAT_WARNING` для PaperTrail на Rails 8.1.x.

---

## ADR-012: Скоуп работ

**Решение:** только то, что в [CRM-soft-alliance-mvp-v1-scope.md](./CRM-soft-alliance-mvp-v1-scope.md); фичи v1.1/v2.0 и расширения из PRD без изменения scope — **не делаем**.
