# Sidekiq + Redis

## Версия

**Sidekiq 7.x**, **Redis 7.x** (совместимые минорные версии зафиксировать в продакшене и CI).

## Назначение

**Sidekiq** — фоновый исполнитель задач на Ruby с многопоточностью: почта, интеграции, отчёты, тяжёлые вычисления вне HTTP-запроса. **Redis** выступает брокером очередей и хранилищем метаданных Sidekiq (и может использоваться для кэша/сессий при отдельной конфигурации).

## Почему используется в Rails-проектах

Экосистема зрелая, мониторинг через Sidekiq Web UI, хорошая интеграция с Active Job (`config.active_job.queue_adapter = :sidekiq`). Производительность выше, чем у чисто процессных воркеров на некоторых нагрузках, за счёт потоков (с учётом thread-safety кода).

## Типичные сценарии использования

1. **Active Job** — `perform_later` из контроллеров и моделей.
2. **Периодические задачи** — sidekiq-cron, Whenever с отдельным процессом или внешний планировщик.
3. **Повторы и dead letter** — настройка `retry`, мониторинг мёртвых джобов в Web UI.

## Взаимодействие с другими компонентами стека

- **Rails** — джобы в `app/jobs`, сериализация аргументов; важно передавать id, а не большие объекты.
- **PostgreSQL** — воркеры читают/пишут те же модели; избегать долгих блокировок.
- **Redis** — отдельный инстанс или DB index для Sidekiq, не смешивать с кэшем без дисциплины ключей.
- **Docker** — отдельный сервис `sidekiq` и `redis` в Compose; в Kubernetes — отдельные деплойменты.
- **GitHub Actions** — тесты джобов с `inline` или `test` адаптером, не обязательно живой Redis для unit-тестов.

## Ограничения и альтернативы

Код в воркерах должен быть **thread-safe** и идемпотентным где возможно. **Resque** (процессы + Redis), **Good Job** (PostgreSQL), **Solid Queue** (Rails 8+) — альтернативы без Redis или с другой моделью. Замена брокера влияет на операции и код джобов. В стеке закреплены **Sidekiq + Redis**; смена — по согласованию.

## Минимальный пример

```ruby
# config/application.rb
config.active_job.queue_adapter = :sidekiq
```

```ruby
# app/jobs/welcome_job.rb
class WelcomeJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find(user_id)
    UserMailer.welcome(user).deliver_later
  end
end
```

```ruby
# Вызов
WelcomeJob.perform_later(user.id)
```

```yaml
# docker-compose.yml (фрагмент)
services:
  redis:
    image: redis:7-alpine
  sidekiq:
    build: .
    command: bundle exec sidekiq
    environment:
      REDIS_URL: redis://redis:6379/0
    depends_on:
      - redis
```

## Лучшие практики

1. Передавать в джобы **глобальные идентификаторы**, перечитывать состояние из БД внутри `perform`.
2. Настроить **лимиты очередей**, таймауты и мониторинг очереди в продакшене.
3. Обновлять Sidekiq и Redis своевременно; следить за **памятью** Redis и политикой eviction.

## Ссылки

- https://github.com/sidekiq/sidekiq/wiki
- https://redis.io/docs/
- https://guides.rubyonrails.org/active_job_basics.html
