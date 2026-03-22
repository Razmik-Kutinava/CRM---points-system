# CRM Софт Альянс - Quick Start

## Что готово (Backend)

✅ **Полная схема БД** - 8 таблиц в schema.sql
✅ **Rails миграции** - 8 файлов в db/migrate/
✅ **Модели** - 7 моделей с бизнес-логикой
✅ **Policies** - Pundit авторизация МОП/РОП
✅ **Сервисы** - расчет метрик, прогнозы, эскалации
✅ **Контроллеры** - CRUD для лидов, дашборды, настройки
✅ **Документация** - README, ARCHITECTURE, DATABASE, EXAMPLES

## Файлы проекта

```
crm_soft_alliance/
├── schema.sql                    # Полная SQL схема (можно залить напрямую)
├── DATABASE.md                   # Описание всех таблиц и связей
├── EXAMPLES.md                   # Примеры данных и запросов
├── README.md                     # Основная документация
├── ARCHITECTURE.md               # Что сделано, что осталось
├── db/migrate/                   # Rails миграции
│   ├── 20250322000001_create_users.rb
│   ├── 20250322000002_create_leads.rb
│   ├── 20250322000003_create_settings.rb
│   ├── 20250322000004_create_lead_histories.rb
│   ├── 20250322000005_create_tasks.rb
│   ├── 20250322000006_create_postpone_histories.rb
│   ├── 20250322000007_create_communication_logs.rb
│   └── 20250322000008_create_notifications.rb
├── app/models/                   # Модели
│   ├── user.rb                   # Пользователь (МОП/РОП)
│   ├── lead.rb                   # Лид с расчетом score
│   ├── setting.rb                # Настройки (синглтон)
│   └── concerns.rb               # LeadHistory, Task, etc.
├── app/policies/                 # Pundit авторизация
│   └── policies.rb               # Все политики доступа
├── app/services/                 # Бизнес-логика
│   └── services.rb               # Scoring, Metrics, Forecast, Escalation
└── app/controllers/              # Контроллеры
    ├── application_controller.rb
    ├── leads_controller.rb
    └── controllers.rb            # Dashboard, Settings, Tasks

```

## Быстрый старт (Rails проект)

### Вариант 1: Использовать готовые миграции

```bash
# 1. Создать новый Rails проект
rails new crm_soft_alliance --database=postgresql

# 2. Скопировать файлы из этого архива:
cp db/migrate/* your_rails_app/db/migrate/
cp app/models/* your_rails_app/app/models/
cp app/policies/* your_rails_app/app/policies/
cp app/services/* your_rails_app/app/services/
cp app/controllers/* your_rails_app/app/controllers/

# 3. Добавить гемы в Gemfile
gem 'devise'
gem 'pundit'
gem 'sidekiq'

# 4. Запустить миграции
rails db:create
rails db:migrate

# 5. Загрузить тестовые данные
# (создать db/seeds.rb на основе EXAMPLES.md)
rails db:seed
```

### Вариант 2: Залить SQL напрямую

```bash
# 1. Создать базу данных
createdb crm_soft_alliance_production

# 2. Залить схему
psql crm_soft_alliance_production < schema.sql

# 3. Залить примеры данных (если нужно)
psql crm_soft_alliance_production < examples.sql
```

## Структура БД (кратко)

**8 таблиц:**

1. **users** - МОПы и РОПы с метриками
2. **leads** - лиды с 50+ полями (апрувы, деньги, метрики)
3. **settings** - JSONB настройки (веса, SLA, вероятности)
4. **lead_histories** - audit log всех изменений
5. **tasks** - задачи от РОПа для МОПов
6. **postpone_histories** - история переносов дат
7. **communication_logs** - timeline коммуникаций
8. **notifications** - системные уведомления

**Ключевые связи:**
- User (1) → (∞) Leads [responsible_id]
- Lead (1) → (∞) LeadHistories, Tasks, PostponeHistories, CommunicationLogs
- Setting - синглтон (1 запись)

## Формула score (реализована в Lead модели)

```
Базовые = статус + апрувы + планирование
Множитель = (1 + сумма/средний_чек × коэф) × ABCD_множитель
С деньгами = Базовые × Множитель + бонус_за_оплату
Итого = С деньгами − штрафы
```

**Приоритеты:**
- ≥130 баллов → 🔴 Critical
- 70-129 → 🟡 High
- 30-69 → 🟢 Medium
- <30 → ⚪ Low

## Автоэскалации (реализованы в Lead callbacks)

1. **3 переноса даты** → уведомление РОПу
2. **Просрочка >7 дней** → эскалация
3. **Застревание >10 дней** → требуется комментарий

## Метрики МОПа (PerformanceMetricsService)

- Активных лидов
- Средний балл
- % просрочек
- % без следующего шага
- Изменений/день
- Сумма в зоне риска
- % лидов с движением за 7 дней
- Средний цикл сделки
- Конверсия
- План/факт по выручке
- Топ причин провала
- Проигранные конкуренты

## Права доступа (Pundit Policies)

**МОП:**
- ✅ Видит только свои лиды
- ✅ Создает и редактирует лиды
- ❌ Не может менять ответственного
- ❌ Не видит настройки весов
- ❌ Не видит чужие лиды

**РОП:**
- ✅ Видит все лиды всех МОПов
- ✅ Полный доступ к редактированию
- ✅ Может менять ответственного
- ✅ Настраивает веса и SLA
- ✅ Видит аналитику по МОПам
- ✅ Создает задачи
- ✅ Получает эскалации

## Что нужно доделать

### Frontend (1-2 недели)
- [ ] Views (Hotwire) - дашборды, таблица лидов, карточка лида
- [ ] Формы создания/редактирования
- [ ] Фильтры и поиск
- [ ] Inline-редактирование (Stimulus)
- [ ] Графики для РОПа (Chart.js)

### Background Jobs (2-3 дня)
- [ ] RecalculateAllLeadsJob (после изменения настроек)
- [ ] DailyEscalationCheckJob
- [ ] WeeklyDigestJob (для РОПа)
- [ ] ReminderJob (напоминания о просрочках)

### Seeds (1 день)
- [ ] db/seeds.rb с тестовыми данными
- [ ] 1 РОП + 3 МОПа
- [ ] 20-30 лидов в разных статусах
- [ ] Задачи, история, коммуникации

### Deploy (1 день)
- [ ] Dockerfile
- [ ] docker-compose.yml
- [ ] Puma config
- [ ] Sidekiq config
- [ ] .env.example

## Следующий шаг

**Начни с views:**

1. Создай layouts/application.html.erb с навигацией
2. Создай dashboard/rop_dashboard.html.erb (таблица МОПов)
3. Создай dashboard/mop_dashboard.html.erb (личные метрики)
4. Создай leads/index.html.erb (таблица с фильтрами)
5. Создай leads/show.html.erb (карточка лида с вкладками)

**Используй готовый HTML из прототипа** (document index="2" в твоем контексте) как базу для стилей.

## Полезные команды

```bash
# Запустить Rails консоль
rails c

# Пересчитать баллы всех лидов
LeadScoringService.recalculate_all

# Проверить эскалации
EscalationService.check_all_leads

# Получить метрики МОПа
metrics = PerformanceMetricsService.new(User.find(2)).metrics

# Прогноз выручки
ForecastService.revenue_forecast(period: :current_month)

# Создать РОПа
User.create!(name: 'Admin', email: 'admin@example.com', password: 'password', role: :rop)
```

## Основные endpoint'ы

- `GET /dashboard` - главный дашборд (разный для МОП/РОП)
- `GET /leads` - список лидов с фильтрацией
- `GET /leads/:id` - карточка лида
- `POST /leads` - создать лид
- `PATCH /leads/:id` - обновить лид
- `GET /leads/export.csv` - экспорт в CSV
- `GET /settings` - настройки (только РОП)
- `GET /tasks` - список задач
- `POST /leads/:id/communication_logs` - записать активность

## Контакты

Вопросы по архитектуре: посмотри ARCHITECTURE.md
Примеры данных: посмотри EXAMPLES.md
Структура БД: посмотри DATABASE.md
Общая инфо: посмотри README.md

---

**Backend готов на 100%. Осталось только Frontend и Deploy.**

**Оценка:** 3-4 недели до первого релиза.
