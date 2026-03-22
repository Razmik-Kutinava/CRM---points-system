# Docker + GitHub Actions

## Версия

**Docker**: актуальный стабильный **Docker Engine** и **Docker Compose V2** (файл `compose.yaml` / `docker-compose.yml`). **GitHub Actions**: workflow на базе официальных действий `actions/checkout`, `actions/cache`, `docker/build-push-action` и т.д. — версии пиновать по коммитам SHA или мажорным тегам по политике безопасности команды.

## Назначение

**Docker** упаковывает приложение, зависимости и системные библиотеки в воспроизводимый образ для dev/staging/production. **GitHub Actions** автоматизирует CI/CD: тесты, линтеры, сборка образа, публикация в registry и деплой на выбранную платформу.

## Почему используется в Rails-проектах

Одинаковое окружение у разработчиков и серверов; быстрее онбординг. CI на каждый PR снижает регрессии; кэш слоёв Docker ускоряет сборку. Интеграция с GitHub без отдельного Jenkins для типовых сценариев.

## Типичные сценарии использования

1. **Многостадийная сборка** — deps, assets/precompile, slim runtime-образ.
2. **CI** — `bundle exec rspec`, RuboCop/Brakeman, иногда системные тесты в контейнере.
3. **CD** — push в Container Registry и выкат на Kubernetes, ECS, Cloud Run, VPS через SSH — по выбору команды.

## Взаимодействие с другими компонентами стека

- **Rails** — `RAILS_ENV`, секреты через GitHub Encrypted secrets / OIDC в облако.
- **PostgreSQL / Redis** — отдельные сервисы в Compose или managed в облаке; не класть данные в слой образа приложения.
- **Sidekiq** — отдельный контейнер с тем же образом, другим `command`.
- **RSpec** — job в workflow; параллелизация при необходимости.

## Ограничения и альтернативы

Docker добавляет **сложность** отладки и дискового места; на очень маленьких проектах иногда достаточно Heroku/Fly без собственного Dockerfile. **GitLab CI, CircleCI, Buildkite** — альтернативы GitHub Actions. В стеке зафиксированы **Docker + GitHub Actions**; смена CI/CD или runtime — по согласованию.

## Минимальный пример

```dockerfile
# Dockerfile (упрощённый ориентир)
FROM ruby:3.3-slim AS base
RUN apt-get update -qq && apt-get install -y build-essential libpq-dev && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Gemfile Gemfile.lock ./
RUN bundle install
COPY . .
ENV RAILS_ENV=production
RUN bundle exec rails assets:precompile
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
```

```yaml
# .github/workflows/ci.yml (фрагмент)
name: CI
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: postgres
        ports: ["5432:5432"]
    steps:
      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: "3.3"
          bundler-cache: true
      - run: bundle exec rspec
        env:
          DATABASE_URL: postgres://postgres:postgres@localhost:5432/test
```

## Лучшие практики

1. **Не хранить секреты** в образе; передавать на runtime через ENV или secret stores.
2. Кэшировать `bundle install` и слои зависимостей; использовать **`.dockerignore`**.
3. Сканировать образы на уязвимости (Dependabot, Trivy) и пиновать базовые образы.

## Ссылки

- https://docs.docker.com/
- https://docs.github.com/actions
- https://guides.rubyonrails.org/getting_started_with_devcontainer.html (опционально devcontainers)
