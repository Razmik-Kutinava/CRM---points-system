# Готовность к разработке кода — анализ и остаточные задачи

**Дата:** 22 марта 2026  
**Назначение:** что уже зафиксировано документами и что нужно **до/во время** первого спринта кода, чтобы не было блокеров.

---

## 1. Что уже закрыто документами

| Артефакт | Статус |
|----------|--------|
| Границы MVP | [CRM-soft-alliance-mvp-v1-scope.md](./CRM-soft-alliance-mvp-v1-scope.md) |
| Формула баллов | [SCORING_SPEC.md](./SCORING_SPEC.md) |
| Права | [PERMISSIONS_MATRIX.md](./PERMISSIONS_MATRIX.md) |
| Экраны | [SCREENS_SPEC.md](./SCREENS_SPEC.md) |
| Статусы и переходы | [LEAD_LIFECYCLE.md](./LEAD_LIFECYCLE.md) |
| Согласованность | [DOCUMENTATION-CONSISTENCY-ANALYSIS.md](./DOCUMENTATION-CONSISTENCY-ANALYSIS.md) |
| Решения для кода | [ADR.md](./ADR.md) |
| Псевдокод скоринга | [../technical/SCORE_CALCULATOR.md](../technical/SCORE_CALCULATOR.md) |
| Схема БД (описание) | [CRM-soft-alliance-database-structure.md](./CRM-soft-alliance-database-structure.md) |

**Вывод:** продуктовая и техническая база для старта **достаточна**. Противоречия сведены; статусы, **вложенные** `weights` (после миграции), PaperTrail, синхронный скоринг и эскалации описаны в ADR; в коде есть `ScoreCalculator`, AASM на `Lead`, `docker-compose.yml` и `.env.example`.

---

## 2. Что нужно сделать перед/в первые дни кода (обязательно)

### 2.1. Зафиксировать в коде (один раз)

1. **Маппинг** русских статусов → ключи `status_weights` — через AASM (`new_lead`, …) и `ScoreCalculator::STATUS_STRING_TO_AASM_KEY` / `LeadStateMachine::STATUS_DB_TO_AASM`.
2. **Enum `failure_reason`** — в модели: `price`, `terms`, `competitor`, `budget`, `other`; подписи для UI — по мере вёрстки.
3. **Канон аудита:** изменения полей карточки — **PaperTrail** (`versions`); `lead_histories` — под бизнес-события (см. ADR-004).

### 2.2. Инфраструктура репозитория

| Задача | Почему |
|--------|--------|
| `paper_trail` в Gemfile + миграция `versions` | ADR-004 — **сделано** |
| `docker-compose.yml` (PostgreSQL) | Локальная БД — **сделано** |
| `.env.example` | DATABASE_*, PT_SILENCE_AR_COMPAT_WARNING — **сделано** |

### 2.3. Тесты на критический путь

- Минимум: `ScoreCalculator` — базовые примеры в `spec/services/score_calculator_spec.rb`; далее сценарии из SCORING_SPEC §9; `LeadPolicy` (МОП не видит чужие лиды).

---

## 3. Что можно отложить (не блокирует старт)

- HTML-views и Stimulus — после работающего API/серверного рендера по желанию.
- 2FA, Bitrix, Sidekiq — вне MVP.
- Нативный PG ENUM для `failure_reason` — только если понадобится на уровне БД.

---

## 4. Риски (контролировать в ревью)

1. **Рекурсия колбэков** при обновлении `score`/`priority` — использовать `update_columns` или флаг.
2. **Соответствие** ключей `weights` миграции и SCORING — при расхождении тесты упадут сразу.
3. **Дублирование** `lead_histories` и PaperTrail — не писать одно и то же дважды без схемы.

---

## 5. Краткий чеклист «можно писать код»

- [ ] Прочитан [ADR.md](./ADR.md)
- [x] Канон: поля карточки — PaperTrail; `lead_histories` — бизнес-события (ADR-004)
- [x] Enum `failure_reason` в модели
- [x] PaperTrail + миграция `versions`
- [x] `ScoreCalculator` + стартовые RSpec
- [ ] Seeds: 1 РОП, 3 МОП, 20 лидов (по запросу спринта)

Когда отмечены оставшиеся пункты по команде — **разработка по MVP может идти полным ходом**.
