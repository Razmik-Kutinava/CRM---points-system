# Backend Testing Guide — CRM «Софт Альянс»

**Версия:** 1.2  
**Дата:** 22 марта 2026  
**Статус:** Утверждено для тестирования бэкенда перед фронтендом  
**Связанные документы:** `docs/product/CRM-soft-alliance-mvp-v1-scope.md`, `docs/product/SCORING_SPEC.md`, `docs/product/PERMISSIONS_MATRIX.md`, `docs/product/LEAD_LIFECYCLE.md`, `docs/product/ADR.md`  
**Сводка готовности проекта (проценты, пробелы):** [`PROJECT-READINESS.md`](./PROJECT-READINESS.md)  
**План прогона RSpec:** [`TEST-RUN-PLAN-2026-03.md`](./TEST-RUN-PLAN-2026-03.md)  
**Отчёты о прогонах и troubleshooting:** `docs/troubleshooter/` (например `TEST-RUN-2026-03-22.md`)

### Содержание

| § | Раздел |
|---|--------|
| 0 | Состояние кода |
| 1 | Цель |
| 2 | Предварительные условия |
| 3 | Модели и бизнес-логика |
| 4 | API (все ресурсы v1, health, JSON) |
| 5 | Сквозной `rails runner` |
| 6 | Автотесты RSpec + `rake backend:verify` |
| 7 | PaperTrail |
| 8 | Матрица API |
| 9 | CI и БД |
| 10 | Чек-лист |
| 11 | Следующие шаги |
| 12 | Приложение (примеры данных) |

---

## 0. Состояние кода (важно)

Перед запуском примеров учитывайте:

| Область | Сейчас в репозитории |
|--------|----------------------|
| API | Префикс **`/api/v1/`** (не корень `/leads`) |
| AASM на `Lead` | Заданы **состояния**; **события** (`send_kp!` и т.п.) могут отсутствовать — смену статуса проверяйте через **`update!(status: "…")`** или добавьте события в `LeadStateMachine` |
| `LeadPolicy::Scope` | Пока возвращает **все** лиды для залогиненного пользователя — сценарии «МОП видит только свои» станут валидны после доработки scope по `PERMISSIONS_MATRIX.md` |
| `EscalationService` | Описан в ADR; **отдельного класса в `app/` может не быть** — блок про эскалации помечайте как проверку после реализации |
| `settings.weights` | **Вложенная** структура (`status_weights`, `approval_weights`, …) — см. `docs/product/ADR.md` ADR-002 |
| Seeds | По умолчанию: **4 пользователя** (1 РОП + 3 МОП), **лиды в seeds не создаются** — ожидаемые числа в чек-листе поправьте после расширения `db/seeds.rb` |

---

## 1. Цель документа

Дать полное, пошаговое руководство по тестированию бэкенда CRM **без фронтенда**.  
Все тесты выполняются через:

- `rails console`
- `rails runner`
- `rspec` (если написали тесты)
- `curl` (для API)

После прохождения всех тестов бэкенд считается готовым к подключенению фронтенда.

---

## 2. Предварительные условия

### 2.1. Убедиться, что всё установлено

```bash
ruby -v        # должен совпадать с .ruby-version (см. также ruby в Gemfile)
bin/rails -v   # Rails 8.x
psql --version # >= 14, если PostgreSQL локально
```

В **WSL** при ошибке rbenv «version … is not installed» см. `docs/troubleshooter/WSL-RUBY-RBENV.md`.

Redis в текущем MVP в стеке может не использоваться — опционально.

### 2.2. Подготовить базу данных

```bash
bin/rails db:drop db:create db:migrate db:seed
```

Убедитесь, что в `config/database.yml` / `.env` заданы `DATABASE_HOST`, `DATABASE_USER`, `DATABASE_PASSWORD` (см. `.env.example`). Для Docker: `docker compose up -d` в корне проекта.

### 2.3. Проверить seeds

```bash
bin/rails runner "puts 'Users: ' + User.count.to_s; puts 'Leads: ' + Lead.count.to_s"
```

**Ожидаемый вывод после типовых seeds:** пользователей ≥ 4, лидов — по факту сида (сейчас часто **0 лидов**, пока не добавите генерацию в `db/seeds.rb`).

### 2.4. Запустить сервер

```bash
bin/rails server -p 3000 -e development
```

---

## 3. Тестирование моделей и бизнес-логики

### 3.1. Тест 1: Создание лида с обязательными полями

**Цель:** Убедиться, что лид создаётся при заполнении обязательных полей (`company`, `lpr`, `amount`, `status`, `responsible`).

**Команда в консоли:**

```ruby
mop = User.find_by(role: :mop) || User.first
lead = Lead.new(
  company: "Тестовая компания",
  lpr: "Иванов Иван",
  amount: 500_000,
  status: "Новый лид",
  next_step: "Позвонить клиенту",
  next_date: Date.tomorrow,
  responsible_id: mop.id
)
lead.save!
puts "✅ Лид создан: #{lead.id}"
```

**Ожидаемый результат:** Лид сохраняется, возвращается ID.

**Проверка ошибок:**

```ruby
lead = Lead.new(company: "Без ЛПР")
lead.save
puts lead.errors.full_messages
# Ожидаются ошибки по отсутствующим обязательным полям (lpr, amount, responsible, …)
```

---

### 3.2. Тест 2: Обновление лида

**Цель:** Проверить, что поля `next_step`, `next_date`, `paid_amount` обновляются.

```ruby
lead = Lead.first
lead.update!(next_step: "Новый шаг")
lead.update!(next_date: Date.tomorrow + 1.day)
lead.update!(paid_amount: 100_000)
puts "✅ Поля: next_step=#{lead.next_step}, next_date=#{lead.next_date}, paid_amount=#{lead.paid_amount}"
```

---

### 3.3. Тест 3: Смена статуса (AASM / колонка `status`)

**Цель:** Проверить, что статус в БД — русские строки из воронки, и что `ScoreCalculator` / валидации согласованы с ними.

Сейчас переходы можно моделировать **прямым присвоением** `status` (если события AASM ещё не добавлены):

```ruby
mop = User.find_by(role: :mop) || User.first
lead = Lead.create!(
  company: "Тест статусов",
  lpr: "Петров",
  amount: 1_000_000,
  status: "Новый лид",
  next_step: "Отправить КП",
  next_date: Date.tomorrow,
  responsible_id: mop.id
)

lead.update!(status: "КП отправлено")
lead.update!(status: "Согласие на КП")
lead.update!(status: "Договор отправлен")
lead.update!(status: "Договор подписан", expected_payment_date: 1.week.from_now.to_date)

lead.update!(paid_amount: 1_000_000, actual_payment_date: Date.current)
lead.update!(status: "Счет оплачен")

lead.update!(status: "Отгружено")
puts "✅ Финальный статус: #{lead.status}"
```

**Если в проекте добавлены события AASM** (`send_kp!`, …), замените блок на вызовы событий по фактическим именам из `LeadStateMachine`.

**Валидации:** для «Счет оплачен» нужны `paid_amount > 0` и `actual_payment_date`; для «Договор подписан» — `expected_payment_date`; для «Провал» — `failure_reason`.

---

### 3.4. Тест 4: Валидации по статусам

**Цель:** Система не даёт сохранить недопустимое сочетание статуса и полей.

```ruby
lead = Lead.create!(
  company: "Валидация",
  lpr: "Тест",
  amount: 100_000,
  status: "Счет оплачен",
  responsible: User.find_by(role: :mop) || User.first
)
# Ожидаемо: ошибки, если нет paid_amount / actual_payment_date
puts lead.errors.full_messages unless lead.persisted?
```

---

### 3.5. Тест 5: Балльная система (ScoreCalculator)

**Цель:** Проверить расчёт по формуле из `SCORING_SPEC.md` и вложенным весам в `Setting.instance.weights`.

```ruby
mop = User.find_by(role: :mop) || User.first
lead = Lead.create!(
  company: "Тест баллов",
  lpr: "Сидоров",
  amount: 1_000_000,
  status: "Счет оплачен",
  next_step: "Отгрузка",
  next_date: Date.tomorrow,
  paid_amount: 1_000_000,
  actual_payment_date: Date.current,
  lpr_established: true,
  price_agreed: true,
  contract_signed: true,
  responsible_id: mop.id
)

score = ScoreCalculator.calculate(lead)
puts "✅ Баллы: #{score}, priority: #{lead.priority}"
```

Сверяйте порядок величины с примерами в `SCORING_SPEC.md` (точное число зависит от весов в БД).

**Имена boolean-полей в модели** — как в схеме (`assortment_agreed`, `security_passed`, …), не сокращения из черновика.

---

### 3.6. Тест 6: Эскалации

**Цель:** При просрочке `next_date` / счётчике переносов создаются уведомления РОПу — **после реализации** `EscalationService` (или аналога) по ADR.

```ruby
# Пример заготовки — замените на реальный API, когда сервис появится в app/
# escalations = EscalationService.check(lead)
# puts escalations.inspect
```

До реализации сервиса отметьте пункт в чек-листе как «не применимо».

---

### 3.7. Тест 7: Задачи

**Цель:** Создание и обновление задач (`Task`).

```ruby
mop = User.find_by(role: :mop) || User.first
rop = User.find_by(role: :rop) || User.last

task = Task.create!(
  title: "Срочно пересчитать КП",
  description: "Добавить скидку 5%",
  assigned_to: mop,
  created_by: rop,
  deadline: 3.days.from_now,
  lead: Lead.first
)
puts "✅ Задача: #{task.id}"

Task.where(assigned_to: mop).count # просмотр очереди МОПа
```

Поле статуса задачи в БД — строка (например `open` / `completed`); уточните по `db/schema.rb` и контроллеру.

---

### 3.8. Тест 8: Права доступа (Pundit)

**Цель:** МОП — только свои лиды, РОП — все (по матрице прав).

Сейчас `LeadPolicy::Scope` может возвращать `scope.all` — **после доработки** проверка будет иметь смысл:

```ruby
mop = User.find_by(role: :mop) || User.first
rop = User.find_by(role: :rop) || User.last

mop_leads = LeadPolicy::Scope.new(mop, Lead).resolve
rop_leads = LeadPolicy::Scope.new(rop, Lead).resolve
puts "МОП: #{mop_leads.count}, РОП: #{rop_leads.count}"
```

Добавьте тесты на `destroy?` / `update?`, когда политика расширена под роли.

### 3.9. Статус «Провал» и `failure_reason`

**Цель:** enum в БД (`price`, `terms`, `competitor`, `budget`, `other`) и обязательность причины при «Провал».

```ruby
mop = User.find_by(role: :mop) || User.first
lead = Lead.new(
  company: "Провал тест",
  lpr: "Иванов",
  amount: 100_000,
  status: "Провал",
  responsible: mop
)
lead.save
puts lead.errors.full_messages # ожидается ошибка на failure_reason

lead.failure_reason = :price
puts lead.save! # должно сохраниться
puts "Score при провале: #{ScoreCalculator.calculate(lead)}" # ожидается 0
```

---

## 4. Тестирование API

Базовый URL: **`http://localhost:3000/api/v1`**. Аутентификация — **Devise session** (для `curl` удобнее **cookie-jar** или клиент с поддержкой сессий; чистый JSON без сессии может вернуть 401).

### 4.1. Сессия (пример с cookie)

```bash
curl -c cookies.txt -b cookies.txt -X POST "http://localhost:3000/users/sign_in" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "user[email]=mop1@example.local&user[password]=password123"
```

Форма входа Devise по умолчанию HTML; для API-интеграции позже стоит зафиксировать контракт (токен / JWT) в отдельном документе.

### 4.2. Список лидов

```bash
curl -b cookies.txt "http://localhost:3000/api/v1/leads"
```

### 4.3. Создание лида (POST)

```bash
curl -b cookies.txt -X POST "http://localhost:3000/api/v1/leads" \
  -H "Content-Type: application/json" \
  -d "{\"lead\":{\"company\":\"API тест\",\"lpr\":\"Тестов\",\"amount\":\"500000\",\"responsible_id\":1}}"
```

Подставьте реальный `responsible_id` из БД.

### 4.4. Обновление лида (PATCH)

```bash
curl -b cookies.txt -X PATCH "http://localhost:3000/api/v1/leads/1" \
  -H "Content-Type: application/json" \
  -d "{\"lead\":{\"next_step\":\"Новый шаг\"}}"
```

### 4.5. Удаление лида (DELETE)

```bash
curl -b cookies.txt -X DELETE "http://localhost:3000/api/v1/leads/1"
```

Ответы по кодам (403/404) зависят от политик — проверяйте после их настройки.

### 4.6. Health-check (без сессии)

```bash
curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/up
# Ожидается: 200 (Rails поднялся, без исключений при загрузке)
```

Используется балансировщиками и мониторингом; JSON-тело не обязательно.

### 4.7. Настройки (`GET/PATCH /api/v1/settings`)

Синглтон: один маршрут **resource** (без `:id`).

```bash
# Показать
curl -b cookies.txt "http://localhost:3000/api/v1/settings"

# Обновить (пример: только разрешённые ключи из контроллера)
curl -b cookies.txt -X PATCH "http://localhost:3000/api/v1/settings" \
  -H "Content-Type: application/json" \
  -d "{\"setting\":{\"sla_rules\":{\"max_days_in_status\":12}}}"
```

Проверьте в консоли: `Setting.instance.reload` — JSON вложенных `weights` не должен ломаться.

### 4.8. История лидов — `lead_histories` (`/api/v1/lead_histories`)

Полный REST: `index`, `show`, `create`, `patch`, `delete`.

```bash
curl -b cookies.txt "http://localhost:3000/api/v1/lead_histories"
curl -b cookies.txt "http://localhost:3000/api/v1/lead_histories/1"
```

Для `POST` подставьте валидные `lead_id`, `user_id` и обязательные поля модели (см. `db/schema.rb` и `permit_record` в `Api::V1::BaseController`).

### 4.9. Задачи — `tasks` (`/api/v1/tasks`)

```bash
curl -b cookies.txt "http://localhost:3000/api/v1/tasks"
curl -b cookies.txt -X POST "http://localhost:3000/api/v1/tasks" \
  -H "Content-Type: application/json" \
  -d "{\"task\":{\"title\":\"Задача API\",\"assigned_to_id\":1,\"created_by_id\":2,\"lead_id\":1}}"
```

Проверьте ответ **422** при отсутствии `title` / неверных FK.

### 4.10. Переносы — `postpone_histories` (`/api/v1/postpone_histories`)

Аналогично полному REST; проверьте связь с `lead_id`, `user_id` и бизнес-правилами переноса (когда будут в модели).

### 4.11. Коммуникации — `communication_logs` (`/api/v1/communication_logs`)

```bash
curl -b cookies.txt "http://localhost:3000/api/v1/communication_logs"
```

Убедитесь, что фильтрация по лиду/правам (если добавите) совпадает с политикой.

### 4.12. Уведомления — `notifications` (`GET/GET/PATCH` без `create/destroy`)

```bash
curl -b cookies.txt "http://localhost:3000/api/v1/notifications"
curl -b cookies.txt "http://localhost:3000/api/v1/notifications/1"
curl -b cookies.txt -X PATCH "http://localhost:3000/api/v1/notifications/1" \
  -H "Content-Type: application/json" \
  -d "{\"notification\":{\"read\":true}}"
```

Уточните допустимые атрибуты в `NotificationsController` и схеме.

### 4.13. Формат JSON и граничные случаи

- **Числа и деньги:** в JSON часто передают строки для `decimal` — проверьте, что ответ сервера сериализует ожидаемо (`amount`, `paid_amount`).
- **Даты:** `next_date`, `actual_payment_date` — формат ISO (`YYYY-MM-DD`) в JSON.
- **401 без cookie:** любой `GET /api/v1/leads` без входа → ожидайте редирект на логин или 401 в зависимости от настройки Devise/Warden для JSON (зафиксируйте фактическое поведение).
- **422:** невалидные параметры — тело `{ "errors": [...] }` у лидов (см. контроллер).

### 4.14. Strong params и роли (приёмочные проверки)

Когда `LeadPolicy` и scope будут доработаны:

- МОП не должен менять `responsible_id` на чужого или видеть чужие лиды через `index`.
- РОП — расширенные операции (например `destroy`) — сверить с `PERMISSIONS_MATRIX.md`.

До доработки политик фиксируйте текущее поведение и помечайте тесты как «ожидает доработки политики».

---

## 5. Сквозной сценарий (rails runner)

Создайте файл `test/backend_integration_runner.rb` (не используйте суффикс `*_test.rb` — иначе `rails test` выполнит скрипт при загрузке) и подстройте под факты:

```ruby
# test/backend_integration_runner.rb
require_relative "../config/environment"

puts "\n" + ("=" * 60)
puts "CRM Backend Integration Test"
puts "=" * 60

puts "\n1. Данные..."
raise "Нет пользователей" if User.count.zero?

mop = User.find_by(role: :mop) || User.first

puts "\n2. Создание лида..."
lead = Lead.create!(
  company: "Интеграционный тест",
  lpr: "Тестов Тестович",
  amount: 1_000_000,
  status: "Новый лид",
  next_step: "Позвонить",
  next_date: Date.tomorrow,
  responsible: mop
)
puts "✅ Лид: #{lead.id}"

puts "\n3. Смена статусов (прямое обновление)..."
["КП отправлено", "Согласие на КП", "Договор отправлен"].each do |st|
  lead.update!(status: st)
end
lead.update!(status: "Договор подписан", expected_payment_date: 1.week.from_now.to_date)
puts "✅ Статус: #{lead.status}"

puts "\n4. Оплата..."
lead.update!(paid_amount: lead.amount, actual_payment_date: Date.current, status: "Счет оплачен")
lead.update!(status: "Отгружено")
puts "✅ Статус: #{lead.status}"

puts "\n5. Баллы..."
score = ScoreCalculator.calculate(lead.reload)
puts "✅ Score: #{score}"

# Эскалации — раскомментировать при появлении сервиса
# EscalationService.check(lead2)

puts "\n" + ("=" * 60)
puts "✅ Сценарий завершён"
puts "=" * 60
```

**Запуск:**

```bash
bin/rails runner test/backend_integration_runner.rb
```

---

## 6. Автоматизированное тестирование (RSpec)

Ручные сценарии выше дополняйте **автотестами**, чтобы регрессии ловились в CI.

### 6.1. Пирамида

| Уровень | Что покрывать | Где в проекте |
|--------|----------------|---------------|
| **Модель** | Валидации `Lead` по статусам, `failure_reason`, границы сумм | `spec/models/lead_spec.rb` |
| **Сервис** | `ScoreCalculator` — сценарии из `SCORING_SPEC.md` §9, границы (Провал → 0) | `spec/services/score_calculator_spec.rb` |
| **Политика** | `LeadPolicy`, `TaskPolicy`, … — `resolve`, `destroy?`, `update?` после реализации матрицы | `spec/policies/` |
| **Request** | HTTP-коды и JSON для `/api/v1/*` с залогиненным пользователем (Devise integration test helper или session) | `spec/requests/api/v1/` |
| **Система / smoke** | Опционально: один полный путь «создать лид → patch → score» | `spec/system` или отдельный `runner` в CI |

### 6.2. Минимальные команды

```bash
RAILS_ENV=test bin/rails db:test:prepare
bundle exec rspec
bundle exec rspec spec/services/score_calculator_spec.rb
```

### 6.2.1. Полный автоматический прогон (рекомендуется)

Одна команда выполняет **подготовку тестовой БД**, **весь RSpec** и **сквозной скрипт** `test/backend_integration_runner.rb`:

```bash
bundle exec rake backend:verify
```

Эквивалентно последовательному запуску `db:test:prepare` → `rspec` → `rails runner test/backend_integration_runner.rb` в `RAILS_ENV=test`.

### 6.2.2. Что уже автоматизировано в репозитории

| Файл | Назначение |
|------|------------|
| `spec/requests/health_spec.rb` | `GET /up` → 200 |
| `spec/requests/api/v1/leads_spec.rb` | Лиды: без сессии, CRUD, 422 |
| `spec/requests/api/v1/settings_spec.rb` | GET/PATCH settings |
| `spec/requests/api/v1/lead_histories_spec.rb` | index + create |
| `spec/requests/api/v1/tasks_spec.rb` | index + create |
| `spec/requests/api/v1/postpone_histories_spec.rb` | index + create |
| `spec/requests/api/v1/communication_logs_spec.rb` | index + create |
| `spec/requests/api/v1/notifications_spec.rb` | index, show, update |
| `spec/models/lead_spec.rb` | Валидации, скоринг после save |
| `spec/models/paper_trail_lead_spec.rb` | Версия при смене статуса |
| `spec/services/score_calculator_spec.rb` | Формула баллов |
| `spec/support/devise.rb` | `sign_in` в request specs |
| `spec/support/request_helpers.rb` | `create_user`, `create_lead_for`, `ensure_setting` |

Ручные шаги из §3–4 (консоль, `curl`) по-прежнему опциональны; для регрессии достаточно **RSpec + `rake backend:verify`**.

### 6.3. Request specs — шаблон проверок

Для каждого ресурса из раздела 4:

- **200/201** при валидных данных и авторизованном пользователе.
- **401/302** без сессии (зафиксировать фактическое поведение).
- **422** при невалидном теле.
- **403** после ужесточения Pundit — для запрещённой роли.

Используйте `sign_in user` из Devise test helpers (подключите в `rails_helper` при необходимости) или POST `/users/sign_in` в `before` с сохранением cookie.

### 6.4. Что добавить по мере готовности кода

- Спеки на **`EscalationService`** и колбэки `Lead` (переносы, `postpone_count`).
- Спеки на **сериализацию JSON** (ключи, типы), если появятся dedicated serializers.

---

## 7. PaperTrail и аудит `Lead`

**Цель:** убедиться, что критичные поля попадают в `versions`, а служебные пересчёты не засоряют историю без необходимости.

### 7.1. Консоль после изменения лида

```ruby
u = User.first
# whodunnit в тестах задаётся через PaperTrail.request.whodunnit = u.id в контроллере
lead = Lead.first
PaperTrail.request(whodunnit: u.id.to_s) { lead.update!(status: "КП отправлено") }

v = PaperTrail::Version.where(item_type: "Lead", item_id: lead.id).order(:created_at).last
puts [v.event, v.whodunnit, v.object_changes].inspect
```

### 7.2. Ожидания

- При обычном `update` через приложение — **`whodunnit`** совпадает с id пользователя (если запрос шёл через `ApplicationController`).
- Пересчёт **`score`/`priority`** через `update_columns` в `Lead` **не создаёт** новую версию PaperTrail (колбэки не вызываются) — это нормально; зафиксируйте в ревью, если нужно версионировать и автоскоринг.

### 7.3. Автотест

Реализовано в **`spec/models/paper_trail_lead_spec.rb`**: при смене отслеживаемого поля (`status`) создаётся запись в `versions`.

---

## 8. Матрица проверок API (черновик под приёмку)

Заполняйте колонку «Факт» после прогона. Источник прав — **`docs/product/PERMISSIONS_MATRIX.md`** (обновляйте таблицу при смене политик).

| Метод | Путь | Роль | Ожидаемый HTTP | Что проверить в БД / ответе |
|-------|------|------|----------------|-----------------------------|
| GET | `/up` | — | 200 | — |
| GET | `/api/v1/leads` | МОП | 200 | Только свои `responsible_id` (после scope) |
| GET | `/api/v1/leads` | РОП | 200 | Все лиды |
| POST | `/api/v1/leads` | МОП | 201 | Создан `Lead`, корректный `responsible_id` |
| PATCH | `/api/v1/leads/:id` | МОП | 200 / 403 | Чужой лид → 403 после политики |
| DELETE | `/api/v1/leads/:id` | РОП | 200 / 403 | По матрице |
| GET/PATCH | `/api/v1/settings` | РОП / админ | 200 | Кто может менять настройки — по продукту |
| CRUD | `/api/v1/lead_histories` | … | … | … |
| CRUD | `/api/v1/tasks` | … | … | … |
| CRUD | `/api/v1/postpone_histories` | … | … | … |
| CRUD | `/api/v1/communication_logs` | … | … | … |
| index/show/update | `/api/v1/notifications` | … | … | … |

---

## 9. CI и целостность базы

### 9.1. Чистая схема (как на новом окружении)

```bash
RAILS_ENV=test bin/rails db:drop db:create db:schema:load
# или полный прогон миграций:
# bin/rails db:migrate
```

Убедитесь, что **нет расхождений** между `db/migrate` и `db/schema.rb` после `db:migrate`.

### 9.2. Идемпотентность seeds

```bash
bin/rails db:seed && bin/rails db:seed
```

Второй запуск не должен падать (используйте `find_or_initialize_by` / `first_or_create` в `db/seeds.rb`).

### 9.3. Рекомендуемый pipeline (кратко)

1. `bundle install`
2. **`bundle exec rake backend:verify`** — полный прогон тестовой БД + RSpec + `backend_integration_runner` (см. §6.2.1)
3. Либо по шагам: `RAILS_ENV=test bin/rails db:test:prepare` → `bundle exec rspec` → `bin/rails runner test/backend_integration_runner.rb`
4. Опционально: `bin/brakeman`, `bin/bundler-audit` (если приняты в команде)

---

## 10. Чек-лист готовности бэкенда (расширенный)

### Функциональность

- [ ] **Модели:** валидации, обязательные поля, enum `failure_reason`
- [ ] **Статусы:** переходы согласованы с `LEAD_LIFECYCLE.md` (AASM или `update(status:)`)
- [ ] **ScoreCalculator:** соответствие `SCORING_SPEC.md` и вложенным `weights`
- [ ] **Эскалации:** после появления `EscalationService` — сценарии просрочки / переносов
- [ ] **Задачи, переносы, коммуникации, уведомления:** CRUD или read/update по MVP
- [ ] **Pundit:** scope и экшены по ролям (`PERMISSIONS_MATRIX.md`)

### Данные и инфраструктура

- [ ] **PaperTrail:** версии для ручных изменений `Lead`; осознанное поведение для `score`/`priority`
- [ ] **API:** все маршруты `api/v1/*` из `config/routes.rb` — хотя бы один успешный сценарий + 401 без auth
- [ ] **GET `/up`:** 200
- [ ] **Seeds:** идемпотентны, без ошибок
- [ ] **Тестовая БД:** `db:test:prepare` + зелёный `rspec`

### Документация и контракт

- [ ] Матрица раздела 8 актуальна
- [ ] Запланирован или создан **`docs/frontend/API_REFERENCE.md`** (форматы, коды ошибок)

---

## 11. Следующие шаги

1. Бэкенд стабилен по чек-листу (раздел 10).
2. Разработка фронтенда (Hotwire / отдельный SPA — по решению команды).
3. Зафиксировать **API-контракт** (`docs/frontend/API_REFERENCE.md` или аналог): эндпоинты, тела запросов, коды ответов, авторизация.

---

## 12. Приложение: примеры данных

### 12.1. МОП

```ruby
User.create!(
  email: "mop1@example.com",
  password: "password123",
  password_confirmation: "password123",
  role: :mop,
  name: "Тимур"
)
```

### 12.2. РОП

```ruby
User.create!(
  email: "rop@example.com",
  password: "password123",
  password_confirmation: "password123",
  role: :rop,
  name: "РОП"
)
```

### 12.3. Настройки

Обычно достаточно `Setting.instance` после миграций. Ручное создание — только если понимаете структуру **вложенных** весов (см. `db/migrate/*_restructure_settings_weights_to_nested.rb` и `docs/product/ADR.md`).

---

### 12.4. Пример вложенных `weights` (напоминание)

Не копируйте плоский JSON из старых черновиков. Структура — как в `docs/product/ADR.md` ADR-002 и миграции `RestructureSettingsWeightsToNested`. Проверка: `Setting.instance.weights['status_weights'].keys`.

---

**Документ дополняется по мере появления событий AASM, EscalationService, ужесточения политик и новых эндпоинтов.**
