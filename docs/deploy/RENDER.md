# Деплой на Render.com

## Вариант A: Blueprint (Docker + PostgreSQL)

1. Закоммитьте `render.yaml` и запушьте в GitHub/GitLab.
2. [Render Dashboard](https://dashboard.render.com) → **New** → **Blueprint** → подключите репозиторий.
3. В переменных окружения добавьте **`RAILS_MASTER_KEY`**:
   - локально: содержимое файла `config/master.key` (не коммитьте ключ в git);
   - или сгенерируйте новый: `bin/rails secret` и положите секреты в `credentials` + задайте соответствующий master key.
4. Дождитесь деплоя. `bin/docker-entrypoint` при старте выполняет **`rails db:prepare`** (миграции + сиды не запускаются автоматически — сиды при необходимости вручную: **Shell** на сервисе → `bin/rails db:seed`).

## Вариант B: Вручную (Web Service + PostgreSQL)

1. Создайте **PostgreSQL** (Free или выше), скопируйте **Internal Database URL**.
2. Создайте **Web Service** → подключите репозиторий:
   - **Environment:** Docker
   - **Dockerfile Path:** `Dockerfile`
3. Переменные окружения:

| Переменная | Значение |
|------------|----------|
| `RAILS_ENV` | `production` |
| `RAILS_MASTER_KEY` | из `config/master.key` |
| `DATABASE_URL` | из панели PostgreSQL (или подключите БД через «Link») |
| `SOLID_QUEUE_IN_PUMA` | `true` (очередь Solid Queue в том же процессе, что Puma) |
| `APP_HOST` | опционально: ваш кастомный домен без `https://` |

Render автоматически задаёт `RENDER`, `RENDER_EXTERNAL_HOSTNAME`, `PORT`.

## После первого деплоя

- Проверка: `GET /up` → 200.
- Первый пользователь: `bin/rails db:seed` в **Shell** (РОП/МОП из `db/seeds.rb`) или создайте пользователя через консоль.
- **Важно:** смените пароли сид-пользователей в продакшене.

## Заметки

- **SQLite** для Solid Cache / Queue / Cable лежит в `storage/*.sqlite3` на диске инстанса; при пересоздании инстанса файлы пропадут — для продакшена с высокой нагрузкой рассмотрите вынос очереди в отдельный worker или другой бэкенд.
- **Tailwind:** в Docker образе CSS собирается на этапе `assets:precompile` (см. Dockerfile). Для native build используйте `bin/render-build.sh`.
- **Ruby:** версия в `Dockerfile` (`ARG RUBY_VERSION`) и `.ruby-version` должны совпадать.
