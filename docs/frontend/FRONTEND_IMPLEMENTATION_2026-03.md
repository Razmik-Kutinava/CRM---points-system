# Реализация HTML-фронта (Hotwire + Tailwind) — март 2026

Документ фиксирует **фактически сделанные** изменения в репозитории: серверные страницы (ERB), связка с БД через Rails, права Pundit, правки API и стили.

**Опоры:** `docs/product/SCREENS_SPEC.md`, `docs/product/PERMISSIONS_MATRIX.md`, `docs/design/DESIGN_SYSTEM.md`, стек Hotwire (Turbo + Stimulus/importmap) из проекта.

---

## 1. Архитектура «фронт → БД»

- Браузер ходит на **HTML-маршруты** (`/dashboard`, `/leads`, …) с **cookie-сессией Devise**.
- Данные только через **контроллер → ActiveRecord → PostgreSQL**.
- JSON API `/api/v1/...` сохранён; для отказа в доступе по API добавлена явная отдача **403 JSON** для путей `/api/` (см. ниже).

---

## 2. Авторизация (Pundit)

Реализованы политики по матрице прав:

| Политика | Назначение |
|----------|------------|
| `LeadPolicy` | Scope: МОП — только `responsible_id = user.id`, РОП — все; `destroy?`, `take?`, `change_responsible?` — только РОП |
| `TaskPolicy` | Scope: МОП — задачи с `assigned_to_id = user.id`, РОП — все; создание/редактирование/удаление — по матрице; `complete?` — исполнитель или РОП |
| `NotificationPolicy` | Scope и доступ только к `user_id = current_user.id` |
| `SettingPolicy` | Только РОП |
| `UserPolicy` | Заготовка под админку (РОП) |
| `CommunicationLogPolicy`, `PostponeHistoryPolicy`, `LeadHistoryPolicy` | Доступ через связанный лид (scope как у лидов) |

**API `Lead`:** в `lead_params` для МОП исключается `responsible_id`; при **create** для МОП `responsible_id` принудительно выставляется в `current_user.id`. Поиск записи лида в API — через `policy_scope(Lead)`, чтобы чужой лид давал 404.

**API `Task`:** добавлен `PATCH .../complete` для завершения задачи (исполнитель или РОП).

**HTML:** при `Pundit::NotAuthorizedError` для страниц — редирект с flash; для путей **`/api/`** — всегда JSON 403 с текстом из `PERMISSIONS_MATRIX` (без редиректа HTML по умолчанию).

---

## 3. Маршруты (не API)

- `root` и `GET /dashboard` → `DashboardController#show`
- `resources :leads` + `member patch :take` (назначить ответственным себя — РОП)
- Вложенные `communication_logs` только `create`
- `resources :tasks` + `member patch :complete`
- Синглтон настроек: `resource :setting, path: "settings"` → URL **`/settings`**
- `resources :notifications`, только `index`, `update` (прочитано)
- `GET /login` → редирект на Devise `/users/sign_in`

---

## 4. Контроллеры и экраны

| Контроллер | Экраны / действия |
|------------|-------------------|
| `DashboardController` | МОП: топ-3 по score, критическая зона (просрочка &gt;7 дней или score &lt; 30), метрики pipeline, последние задачи. РОП: выручка за месяц, прогноз (упрощённо), эскалации, таблица МОПов, разбивка по статусам |
| `LeadsController` | CRUD, фильтры (q, status, priority, responsible для РОП, overdue), `take` |
| `TasksController` | Список, CRUD (создание — только РОП по политике), `complete` |
| `SettingsController` | Просмотр/обновление синглтона `Setting` через **структурированную форму** (числа, чекбоксы), не через сырой JSON |
| `NotificationsController` | Список, отметка прочитанным |
| `CommunicationLogsController` | Создание записи timeline с карточки лида |

Модель `Lead`: scope **`active_pipeline`** — лиды не в финальных статусах «Провал», «Счет оплачен», «Отгружено» (для метрик).

---

## 5. Представления и стили

- Общий layout: шапка с навигацией (пункт «Настройки» только у РОП), flash, контент.
- Вход / восстановление пароля: `app/views/devise/sessions/new`, `app/views/devise/passwords/new`. На формах **`data-turbo="false"`**, чтобы не ловить **422** при входе с Turbo (см. `docs/troubleshooter/TAILWIND-DEVISE-TURBO-2026-03.md`).
- **Tailwind:** собранный CSS в **`app/assets/builds/tailwind.css`** (CLI v3 через Node: `npm install` и `npm run build:css`). Исходник директив: `app/assets/tailwind/input.css`, конфиг: `tailwind.config.js`. В layout подключается `stylesheet_link_tag "tailwind"`, затем `application`. **CDN `cdn.tailwindcss.com` не используется** (нет предупреждения в консоли и годится для production).
- Классы ориентированы на **DESIGN_SYSTEM** (slate-900 / yellow-500 и т.д.).

Регистрация пользователей отключена: из модели `User` убран модуль Devise **`registerable`**.

---

## 6. Сиды

После пользователей РОП/МОП создаются **примеры лидов** (по одному на каждого МОП) для проверки дашборда и списков.

---

## 7. Тесты

- Обновлён request-спек API лидов: удаление для МОП запрещено (403), для РОП — разрешено.
- Добавлен `spec/policies/lead_policy_spec.rb` (scope, `destroy?`, `change_responsible?`).

---

## 8. Зависимости

- **Стили:** dev-зависимость **`tailwindcss`** в `package.json`; сборка без gem `tailwindcss-rails` (на Windows бинарь `tailwindcss-ruby` мог давать SIGSEGV). После изменения классов в ERB пересоберите CSS: `npm run build:css`.

---

## Связанные файлы (кратко)

- Политики: `app/policies/*.rb`
- Контроллеры: `app/controllers/dashboard_controller.rb`, `leads_controller.rb`, `tasks_controller.rb`, `settings_controller.rb`, `notifications_controller.rb`, `communication_logs_controller.rb`
- Concern: `app/controllers/concerns/lead_permitted_params.rb`
- Маршруты: `config/routes.rb`
- Вьюхи: `app/views/dashboard`, `leads`, `tasks`, `settings`, `notifications`, `layouts`, `devise`
- Документ продуктовой спеки экранов: `docs/product/SCREENS_SPEC.md`
