# PostgreSQL

## Версия

**16.x** или **17.x** (LTS-ориентир для продакшена; точный минор зафиксировать в Docker/хостинге).

## Назначение

PostgreSQL — реляционная СУБД с поддержкой транзакций ACID, сложных запросов, индексов (в т.ч. GIN/GiST), JSON/JSONB, полнотекстового поиска и расширений — стандартное хранилище для Rails-приложений средней и высокой сложности.

## Почему используется в Rails-проектах

Active Record из коробки заточен под PostgreSQL: миграции, `jsonb`, массивы, диапазоны, advisory locks, хорошая работа с concurrent-миграциями при правильной конфигурации. Экосистема документации и хостингов под Rails+Postgres шире, чем под многие альтернативы.

## Типичные сценарии использования

1. **Транзакционные данные** — пользователи, заказы, связи many-to-many с целостностью на уровне БД.
2. **Запросы и отчёты** — SQL, оконные функции, материализованные представления при необходимости.
3. **Гибрид структуры** — реляционные таблицы + `jsonb` для полей с эволюционирующей схемой (с осторожностью).

## Взаимодействие с другими компонентами стека

- **Rails** — `database.yml`, миграции, `ActiveRecord::Base.connection`.
- **Sidekiq** — не заменяет Postgres; очереди в Redis, персистентное состояние — в Postgres.
- **Docker** — официальный образ `postgres` или managed-сервис (RDS, Cloud SQL, Azure Database for PostgreSQL).
- **GitHub Actions** — сервис-контейнер Postgres для CI или подключение к ephemeral БД.
- **Мониторинг** — метрики подключений, медленные запросы, диск; health приложения может включать проверку `SELECT 1`.

## Ограничения и альтернативы

**MySQL/MariaDB** — распространены, но типы и поведение индексов отличаются; миграции нужно перепроверять. **SQLite** — удобен для dev/прототипов, для высоконагруженного multi-write продакшена часто не выбирают. **NoSQL** (MongoDB и т.д.) решают другие задачи; замена реляционной модели без согласования приводит к рассинхрону с Active Record. Данный стек закрепляет **PostgreSQL** как основу; смена СУБД — только по согласованию.

## Минимальный пример

```yaml
# config/database.yml (фрагмент)
production:
  adapter: postgresql
  encoding: unicode
  database: <%= ENV["DATABASE_NAME"] %>
  username: <%= ENV["DATABASE_USER"] %>
  password: <%= ENV["DATABASE_PASSWORD"] %>
  host: <%= ENV["DATABASE_HOST"] %>
  pool: <%= ENV.fetch("RAILS_MAX_THREADS", 5) %>
```

```ruby
# Пример миграции
class CreatePosts < ActiveRecord::Migration[8.0]
  def change
    create_table :posts do |t|
      t.string :title, null: false
      t.text :body
      t.timestamps
    end
    add_index :posts, :created_at
  end
end
```

## Лучшие практики

1. Ограничения **null/fk/check** в БД дублируют важные правила, не только в моделях Rails.
2. Индексы под реальные запросы; следить за **N+1** через `includes`/`preload` и профилирование.
3. Резервное копирование и **Point-in-Time Recovery** на проде — обязанность инфраструктуры, не приложения.

## Ссылки

- https://www.postgresql.org/docs/
- https://guides.rubyonrails.org/active_record_postgresql.html
