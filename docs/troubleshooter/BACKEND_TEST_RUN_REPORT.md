# Отчёт о прогоне бэкенд-тестов — CRM «Софт Альянс»

**Дата прогона:** 22 марта 2026 (обновление: автоматизация request/model + `rake backend:verify`)  
**Окружение:** Windows, Ruby из `.ruby-version`, PostgreSQL (test DB)

---

## 1. Что запускалось

| Действие | Команда |
|----------|---------|
| Полный автоматический прогон | **`bundle exec rake backend:verify`** |
| Вручную (эквивалент verify) | `RAILS_ENV=test bin/rails db:test:prepare` → `bundle exec rspec` → `bin/rails runner test/backend_integration_runner.rb` |
| Minitest | `bin/rails test` — **0 тестов** (нет классов `test/**/*_test.rb` с примерами) |

Ручные проверки из гайда (**консоль**, **`curl`**) не входят в `rake backend:verify`; при необходимости выполняйте отдельно по `test/BACKEND_TESTING_GUIDE.md`.

---

## 2. Результаты последнего прогона

| Пакет | Результат |
|-------|-----------|
| **RSpec** | **28 examples, 0 failures** |
| **rails runner** | **`test/backend_integration_runner.rb`** — успешно (лид → статусы → оплата → score, например **30**) |
| **`rake backend:verify`** | **exit code 0** |

### 2.1. Состав RSpec (автоматизация бывших «ручных» сценариев API и моделей)

| Файл | Примеры |
|------|---------|
| `spec/requests/health_spec.rb` | `/up` |
| `spec/requests/api/v1/leads_spec.rb` | index без сессии, CRUD, 422 |
| `spec/requests/api/v1/settings_spec.rb` | show, patch `sla_rules` |
| `spec/requests/api/v1/lead_histories_spec.rb` | index, create |
| `spec/requests/api/v1/tasks_spec.rb` | index, create |
| `spec/requests/api/v1/postpone_histories_spec.rb` | index, create |
| `spec/requests/api/v1/communication_logs_spec.rb` | index, create |
| `spec/requests/api/v1/notifications_spec.rb` | index, show, update |
| `spec/models/lead_spec.rb` | валидации, Провал, Счет оплачен, score |
| `spec/models/paper_trail_lead_spec.rb` | версия при смене `status` |
| `spec/services/score_calculator_spec.rb` | формула (как раньше) |

Поддержка: `spec/support/devise.rb` (`sign_in`), `spec/support/request_helpers.rb` (`create_user`, …). В `spec/rails_helper.rb` подключён автозагруз `spec/support/**/*.rb`.

---

## 3. Проблемы и исправления (хронология)

### 3.1. Файл `backend_integration_test.rb` и `rails test`

**Было:** суффикс `*_test.rb` приводил к выполнению скрипта при `bin/rails test`.  

**Сделано:** переименование в **`test/backend_integration_runner.rb`**, обновление гайда.

### 3.2. Расширение автотестов (текущая итерация)

**Было:** только `spec/services/score_calculator_spec.rb` + runner.  

**Сделано:** request specs по всем ресурсам `api/v1`, модели `Lead`, PaperTrail, задача **`lib/tasks/backend.rake`** → **`rake backend:verify`**, обновление **`test/BACKEND_TESTING_GUIDE.md`** (v1.2).

### 3.3. Deprecation Rack `:unprocessable_entity` в RSpec

**Симптом:** предупреждение при `have_http_status(:unprocessable_entity)`.  

**Сделано:** в `leads_spec` для 422 используется **`expect(response.status).to eq(422)`**.

### 3.4. VIPS / Fiddle / PowerShell

Без изменений по смыслу предыдущего отчёта: предупреждения **не блокируют** зелёный прогон; PowerShell `NativeCommandError` на stderr — косметика при `exit 0`.

### 3.5. Расположение отчётов

**Сделано:** отчёты troubleshooting перенесены из **`troubleshooter/`** в корне в **`docs/troubleshooter/`** — единая точка в документации.

---

## 4. Что ещё не автоматизировано

- **Policy specs** (`LeadPolicy::Scope` по МОП/РОП) — после доработки матрицы прав.
- **EscalationService** — когда появится сервис.
- **Идемпотентность `db:seed`** — отдельный сценарий/CI-шаг.
- **Ручной `curl`** и интерактивная консоль — вне `rake backend:verify`.

---

## 5. Итог

Бэкенд проверяется одной командой **`bundle exec rake backend:verify`** (prepare + **28** примеров RSpec + интеграционный runner). Ручные шаги из гайда остаются дополнением, а не обязательным минимумом для регрессии.

---

*При следующем прогоне обновите дату и таблицы; при сбое приложите полный вывод `rake backend:verify`.*
