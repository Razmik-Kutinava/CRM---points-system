# Monitoring: логи + health endpoint

## Версия

Не привязана к отдельному гему: **Rails 8** + стандартный **Action Dispatch Logger** / **Lograge** (опционально), **Puma** как сервер приложения. **Health** — встроенный маршрут `Rails.application.routes.append { get "up" => "rails/health#show" }` в Rails 7+ или кастомный контроллер. Интеграция с **OpenTelemetry** / **Prometheus** — по необходимости, не входит в минимальный стек.

## Назначение

**Логи** — поток событий приложения (запросы, ошибки, бизнес-события) для отладки и расследований. **Health endpoint** — простой HTTP-ответ «приложение живо и может обслуживать трафик», используется балансировщиками и оркестраторами для readiness/liveness.

## Почему используется в Rails-проектах

Минимальный общий знаменатель наблюдаемости без обязательной покупки APM: логи собираются агентом на хосте или платформой (CloudWatch, Datadog, ELK). Health позволяет автоматически убирать нездоровые инстансы из ротации.

## Типичные сценарии использования

1. **Структурированные логи** — JSON в stdout для контейнеров; корреляция по `request_id`.
2. **`/up` или `/healthz`** — 200 OK если приложение загрузилось; опционально проверка БД.
3. **Алерты** — по частоте 5xx и таймаутам на уровне инфраструктуры.

## Взаимодействие с другими компонентами стека

- **Docker / Kubernetes** — liveness/readiness пробы бьют в health URL; логи снимаются с stdout/stderr контейнера.
- **PostgreSQL** — расширенная проверка: выполнить `ActiveRecord::Base.connection.execute("SELECT 1")` в health-экшене (осторожно с нагрузкой и таймаутами).
- **Sidekiq** — отдельный процесс; при необходимости отдельный health или метрики очереди.
- **GitHub Actions** — не прод-мониторинг; артефакты логов при падении job.

## Ограничения и альтернативы

Логи без **ретенции и поиска** мало помогают в инцидентах; нужна внешняя система. Health без проверки зависимостей может показывать 200 при «полуживом» состоянии (БД недоступна). Полноценный **APM, трассировка, SLO** — отдельное решение. Базовый выбор стека — **логи + health**; расширение наблюдаемости — по согласованию.

## Минимальный пример

```ruby
# В Rails 7+ часто уже есть маршрут "up"
# config/routes.rb — если нужен явный алиас
Rails.application.routes.draw do
  get "healthz", to: proc { [200, { "Content-Type" => "text/plain" }, ["ok"]] }
end
```

```ruby
# Расширенная проверка (пример)
class HealthController < ActionController::Base
  def show
    ActiveRecord::Base.connection.execute("SELECT 1")
    render plain: "ok", status: :ok
  rescue StandardError
    head :service_unavailable
  end
end
```

```ruby
# config/environments/production.rb (фрагмент)
config.log_level = :info
config.logger = ActiveSupport::Logger.new($stdout)
```

## Лучшие практики

1. Не логировать **PII и секреты**; маскировать токены и пароли.
2. Единый **request_id** в логах и ответах (заголовок) для связки с поддержкой.
3. Для health избегать тяжёлых проверок на каждый запрос балансировщика; вынести глубокие проверки в отдельный endpoint при необходимости.

## Ссылки

- https://guides.rubyonrails.org/debugging_rails_applications.html#logging
- https://guides.rubyonrails.org/configuring.html#config-logging
- Kubernetes: https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
