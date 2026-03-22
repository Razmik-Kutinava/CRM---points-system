# CRM Софт Альянс — архитектура и статус

**Важно:** полный разбор противоречий между документами и кодом — в [DOCUMENTATION-CONSISTENCY-ANALYSIS.md](./DOCUMENTATION-CONSISTENCY-ANALYSIS.md). Ниже — **фактическое состояние репозитория** и **план**, без перепутывания «уже сделано» и «задумано».

---

## Что есть в репозитории сейчас

### 1. База данных (миграции)

- Таблицы: `users`, `leads`, `settings`, `lead_histories`, `tasks`, `postpone_histories`, `communication_logs`, `notifications` (см. миграции в `db/migrate/`).

### 2. Модели (`app/models/`)

- `User` (Devise, роли МОП/РОП), `Lead`, `Setting`, `LeadHistory`, `Task`, `PostponeHistory`, `CommunicationLog`, `Notification`.
- **Пока нет:** `ScoreCalculator` / сервиса скоринга, колбэков аудита и эскалаций на уровне описания ниже — это **следующий этап** по [SCORING_SPEC.md](./SCORING_SPEC.md) и MVP.

### 3. Политики Pundit (`app/policies/`)

- Есть `ApplicationPolicy` и политики по сущностям; **нужно довести** до [PERMISSIONS_MATRIX.md](./PERMISSIONS_MATRIX.md) (scope МОП/РОП, запрет смены `responsible_id` для МОПа).

### 4. API (`app/controllers/api/v1/`)

- JSON-ресурсы для сущностей; **нет** HTML-контроллеров дашборда/лидов. Внешний партнёрский API в MVP не позиционируется (см. анализ согласованности).

### 5. Не реализовано в коде (но есть в плане MVP)

- Сервисы: расчёт баллов, прогноз, метрики МОПов, эскалации.
- HTML Views (Hotwire), Stimulus, экспорт CSV из UI, seeds по критериям MVP.
- Jobs Sidekiq — **вне** scope MVP v1.0 по продуктовому документу.

---

## План / бэклог (не считать выполненным)

Ниже сохранён ориентир по фронтенду, деплою и возможному расширению после MVP — **проверять актуальность** по [CRM-soft-alliance-mvp-v1-scope.md](./CRM-soft-alliance-mvp-v1-scope.md).

---

## Что осталось доделать (Frontend + Deploy)

### 1. Views (Hotwire)

🔲 **layouts/application.html.erb** - основной layout с навигацией
🔲 **layouts/mop_dashboard.html.erb** - специфичный layout для МОП
🔲 **layouts/rop_dashboard.html.erb** - специфичный layout для РОП

🔲 **dashboard/mop_dashboard.html.erb** - дашборд МОПа
🔲 **dashboard/rop_dashboard.html.erb** - дашборд РОПа с таблицей эффективности
🔲 **dashboard/analytics.html.erb** - страница аналитики

🔲 **leads/index.html.erb** - таблица лидов с фильтрами
🔲 **leads/show.html.erb** - карточка лида с вкладками:
   - Основное
   - Timeline коммуникаций
   - История изменений
   - Задачи
   - История переносов
   
🔲 **leads/_form.html.erb** - форма создания/редактирования лида
🔲 **leads/_filters.html.erb** - панель фильтров

🔲 **settings/show.html.erb** - страница настроек весов

🔲 **tasks/index.html.erb** - список задач

### 2. Stimulus контроллеры (для интерактивности)

🔲 **inline_edit_controller.js** - inline редактирование в таблице
🔲 **filter_controller.js** - живые фильтры без перезагрузки
🔲 **notification_controller.js** - управление уведомлениями
🔲 **chart_controller.js** - графики для дашборда РОПа

### 3. Turbo Frames & Streams

🔲 Обновление метрик без перезагрузки (Turbo Streams)
🔲 Модальные окна для редактирования лидов (Turbo Frames)
🔲 Живое обновление уведомлений (Action Cable)

### 4. Background Jobs (Sidekiq)

🔲 **RecalculateAllLeadsJob** - пересчет после изменения настроек
🔲 **DailyEscalationCheckJob** - ежедневная проверка эскалаций
🔲 **WeeklyDigestJob** - еженедельный отчет РОПу
🔲 **ReminderJob** - напоминания о просрочках

### 5. Mailers (опционально для v1.1)

🔲 **EscalationMailer** - уведомления об эскалациях
🔲 **DigestMailer** - еженедельные дайджесты
🔲 **ReminderMailer** - напоминания о просрочках

### 6. Tests

🔲 **Model tests** - особенно для Lead.recalculate_score!
🔲 **Policy tests** - проверка прав доступа
🔲 **Controller tests** - CRUD операции
🔲 **Service tests** - метрики и прогнозы
🔲 **System tests** - E2E сценарии

### 7. Deploy конфигурация

🔲 **Dockerfile** - для контейнеризации
🔲 **docker-compose.yml** - для локального запуска (Rails + PostgreSQL + Redis)
🔲 **config/puma.rb** - production настройки
🔲 **config/sidekiq.yml** - очереди и workers
🔲 **.env.example** - шаблон переменных окружения

### 8. Seeds (тестовые данные)

🔲 **db/seeds.rb** - создание:
   - 1 РОП
   - 3 МОПа
   - 20-30 лидов с разными статусами
   - Настройки по умолчанию
   - Задачи

---

## Быстрый старт (после завершения Frontend)

### 1. Локальная разработка

```bash
# Установить зависимости
bundle install

# Создать БД и мигрировать
rails db:create db:migrate

# Загрузить тестовые данные
rails db:seed

# Запустить сервер
rails s

# В отдельном терминале - Sidekiq
bundle exec sidekiq

# Войти как РОП: admin@example.com / password
# Войти как МОП: mop1@example.com / password
```

### 2. Production deploy (Timeweb Cloud / Railway)

```bash
# 1. Создать проект на Timeweb
# 2. Подключить PostgreSQL и Redis
# 3. Задать переменные окружения:
#    RAILS_ENV=production
#    SECRET_KEY_BASE=...
#    DATABASE_URL=...
#    REDIS_URL=...

# 4. Deploy через Git
git push timeweb main

# 5. Запустить миграции
rails db:migrate

# 6. Создать первого РОПа через консоль
rails c
User.create!(name: 'Admin', email: 'admin@softaliance.com', password: 'secure_password', role: :rop)
```

---

## Что делать дальше (приоритетный порядок)

### Этап 1: MVP (1-2 недели)
1. Создать базовые views (layouts, dashboard, leads/index, leads/show)
2. Добавить форму создания/редактирования лида
3. Реализовать фильтры в таблице лидов
4. Добавить inline-редактирование через Stimulus
5. Создать страницу настроек для РОПа
6. Загрузить seed данные и протестировать основные сценарии

### Этап 2: Полировка (1 неделя)
1. Добавить графики на дашборд РОПа (Chart.js / ApexCharts)
2. Реализовать уведомления (Action Cable для real-time)
3. Добавить экспорт в CSV с фильтрами
4. Создать страницу аналитики с детальными метриками
5. Настроить Sidekiq jobs для автоматизации

### Этап 3: Production (3-5 дней)
1. Написать тесты для критичной логики
2. Настроить Docker
3. Deploy на Timeweb Cloud
4. Провести нагрузочное тестирование
5. Обучить первых пользователей

### Этап 4: Интеграции (v1.1)
1. Email интеграция (парсинг входящих писем)
2. Bitrix синхронизация
3. Календарь (Google Calendar API)
4. 1C синхронизация для оплат

---

## Технические детали для разработки

### Важные константы

**Статусы лидов (MVP v1.0 — канон в БД как строки):**
```ruby
STATUSES = %w[Новый\ лид КП\ отправлено Согласие\ на\ КП 
              Договор\ отправлен Договор\ подписан 
              Счет\ оплачен Отгружено Провал]
# «Повторная продажа» и др. — вне MVP; колонка status в БД может не содержать лишних значений в UI
```

**Приоритеты:**
```ruby
PRIORITIES = {
  critical: 130, # >= 130 баллов
  high: 70,      # 70-129
  medium: 30,    # 30-69
  low: 0         # < 30
}
```

**Типы коммуникаций:**
```ruby
COMMUNICATION_TYPES = %w[call meeting email comment]
```

### Индексы для производительности

Уже добавлены в миграциях:
- `leads(responsible_id, status)` - для фильтрации МОПа
- `leads(score, priority)` - для сортировки
- `leads(next_date)` - для поиска просрочек
- `lead_histories(lead_id, created_at)` - для timeline
- `notifications(user_id, read)` - для непрочитанных

### Callback'и и доменная логика (целевое состояние по спекам)

По [MVP scope](./CRM-soft-alliance-mvp-v1-scope.md) и [SCORING_SPEC](./SCORING_SPEC.md) в модели `Lead` (и сервисах) предстоит реализовать: пересчёт `score`, логирование в `lead_histories`, переносы в `postpone_histories`, триггеры эскалаций, валидации по статусам. **Текущий код моделей — заготовка; не считать эти callback'и уже существующими.**

---

## Критические моменты

### 1. Производительность

- Скоринг по MVP — **синхронный** при сохранении лида; массовые операции — отдельная задача (после MVP можно обсудить job'ы).

### 2. Безопасность

- Довести Pundit до матрицы прав; audit (IP/user agent) — по спекам в `lead_histories`.

### 3. Данные

- Индексы в миграциях — см. раздел выше; при росте данных — профилирование запросов дашборда.

---

## Итого

| Слой | Статус |
|------|--------|
| Схема БД + миграции | Есть |
| Модели (связи) | Базово |
| Скоринг, валидации, аудит, эскалации | По спекам — в работе |
| Политики МОП/РОП | Требуется ужесточение |
| HTML UI (Hotwire) | Не начато |
| Seeds, Docker, CI | По чеклисту MVP |

**Следующий шаг по коду:** `ScoreCalculator` + колбэки/сервисы по SCORING_SPEC; затем HTML-контроллеры и views по [SCREENS_SPEC.md](./SCREENS_SPEC.md).
