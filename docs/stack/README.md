# Технологический стек веб-приложения (Rails)

Краткая ориентировочная документация для разработки: какие технологии входят в стек, зачем они нужны и как обычно сочетаются в проекте на Ruby on Rails. Документы универсальны и не привязаны к конкретному продукту.

## Состав стека

| Область | Технологии |
|--------|------------|
| Backend | Ruby on Rails 8 |
| База данных | PostgreSQL |
| Frontend (интерактив без SPA) | Hotwire: Turbo + Stimulus |
| Стили | Tailwind CSS |
| Аутентификация | Devise |
| Фоновые задачи | Sidekiq + Redis |
| Развёртывание | Docker + GitHub Actions |
| Тестирование | RSpec |
| Наблюдаемость | Логи приложения + health endpoint |

## Таблица версий (ориентир)

| Компонент | Версия (зафиксировать в проекте) |
|-----------|----------------------------------|
| Ruby | 3.3.x или 3.4.x (совместимо с Rails 8) |
| Ruby on Rails | 8.0.x |
| PostgreSQL | 16.x или 17.x |
| Turbo (Rails) | 2.x (часть `hotwire-rails`) |
| Stimulus | 3.x |
| Tailwind CSS | 4.x |
| Devise | 4.9.x |
| Sidekiq | 7.x |
| Redis | 7.x |
| Docker Engine / Compose | актуальный стабильный релиз |
| GitHub Actions | `actions/*` по рекомендациям GitHub |
| RSpec Rails | 7.x / RSpec 3.13+ |

Точные номера версий следует закрепить в `Gemfile`, `Dockerfile`, CI и инфраструктуре; таблица выше — базовая точка отсчёта для нового проекта.

## Схема взаимодействия компонентов

**Запрос пользователя:** браузер обращается к приложению Rails (Puma/Unicorn и т.д.). Маршруты и контроллеры обрабатывают HTTP; при необходимости читают и пишут данные в **PostgreSQL**.

**Интерфейс:** HTML рендерится на сервере (или частично обновляется через **Turbo**). Локальная интерактивность на странице — через **Stimulus**. Внешний вид — **Tailwind CSS** (утилитарные классы в шаблонах или компонентах).

**Сессии и вход:** **Devise** управляет регистрацией, входом и защищёнными маршрутами; сессии и куки работают в связке с Rails.

**Тяжёлая работа вне запроса:** контроллер или сервис ставит задачу в **Sidekiq**; воркеры забирают задания из очередей, используя **Redis** как брокер и хранилище состояния Sidekiq.

**Развёртывание:** образ приложения собирается через **Docker**; **GitHub Actions** запускает тесты (в т.ч. **RSpec**), линтеры и публикацию образа/деплой по выбранной стратегии.

**Наблюдаемость:** приложение пишет структурированные **логи**; оркестратор или балансировщик опрашивает **health endpoint** для readiness/liveness.

Отклонение от перечисленного стека (другая БД, SPA вместо Hotwire, другой job runner и т.д.) возможно только после явного согласования с командой — иначе расходятся ожидания по коду и эксплуатации.

## Документы по компонентам

| № | Документ | Описание |
|---|----------|----------|
| 1 | [01-backend-ruby-on-rails.md](./01-backend-ruby-on-rails.md) | Ruby on Rails 8 |
| 2 | [02-database-postgresql.md](./02-database-postgresql.md) | PostgreSQL |
| 3 | [03-frontend-hotwire.md](./03-frontend-hotwire.md) | Hotwire (Turbo + Stimulus) |
| 4 | [04-css-tailwind.md](./04-css-tailwind.md) | Tailwind CSS |
| 5 | [05-authentication-devise.md](./05-authentication-devise.md) | Devise |
| 6 | [06-background-jobs-sidekiq-redis.md](./06-background-jobs-sidekiq-redis.md) | Sidekiq + Redis |
| 7 | [07-deployment-docker-github-actions.md](./07-deployment-docker-github-actions.md) | Docker + GitHub Actions |
| 8 | [08-testing-rspec.md](./08-testing-rspec.md) | RSpec |
| 9 | [09-monitoring-logs-health.md](./09-monitoring-logs-health.md) | Логи + health endpoint |

## Официальные точки входа

- Rails: https://rubyonrails.org/
- PostgreSQL: https://www.postgresql.org/docs/
- Hotwire: https://hotwired.dev/
- Tailwind CSS: https://tailwindcss.com/
- Devise: https://github.com/heartcombo/devise
- Sidekiq: https://sidekiq.org/
- Redis: https://redis.io/docs/
- Docker: https://docs.docker.com/
- GitHub Actions: https://docs.github.com/actions
- RSpec: https://rspec.info/
