# RSpec

## Версия

**RSpec Rails 7.x** с **RSpec 3.13+** и **rspec-core** из того же набора (точные версии — в `Gemfile.lock`).

## Назначение

RSpec — фреймворк тестирования для Ruby с BDD-синтаксисом (`describe`/`context`/`it`), матчерами, моками и интеграцией с Rails через `rspec-rails` (модели, запросы, системные тесты, джобы).

## Почему используется в Rails-проектах

Де-факто стандарт для многих команд Rails: выразительные примеры, большая экосистема (FactoryBot, Shoulda, VCR). Хорошо сочетается с минимальными и полными интеграционными тестами.

## Типичные сценарии использования

1. **Модели и сервисы** — unit-спеки с изоляцией внешних вызовов.
2. **Request specs** — HTTP API и HTML-эндпоинты без полного браузера.
3. **System specs** — Capybara + драйвер (Selenium, Cuprite) для критичных пользовательских сценариев.

## Взаимодействие с другими компонентами стека

- **Rails** — `rails generate rspec:install`, поддержка фикстур и транзакционных откатов БД.
- **PostgreSQL** — тестовая БД `rake db:test:prepare`.
- **Devise** — хелперы логина в request/system спеках.
- **Sidekiq** — `Sidekiq::Testing.fake!` или inline для синхронного выполнения в тестах.
- **GitHub Actions** — шаг `bundle exec rspec` в CI.

## Ограничения и альтернативы

Медленные **полные** suite без параллели и без разделения типов тестов. **Minitest** — штатный и быстрый старт, меньше магии. **Cucumber** — для Gherkin-сценариев при требованиях бизнеса. В стеке закреплён **RSpec**; смена фреймворка — по согласованию.

## Минимальный пример

```ruby
# spec/models/user_spec.rb
require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with email and password" do
    user = User.new(email: "a@b.com", password: "password123", password_confirmation: "password123")
    expect(user).to be_valid
  end
end
```

```ruby
# spec/requests/posts_spec.rb
require "rails_helper"

RSpec.describe "Posts", type: :request do
  it "returns success" do
    get posts_path
    expect(response).to have_http_status(:ok)
  end
end
```

## Лучшие практики

1. Следовать **пирамиде тестов**: много быстрых unit, меньше медленных system.
2. Использовать **FactoryBot** (или фикстуры последовательно) без лишних связей в каждом примере.
3. Не тестировать фреймворк; тестировать **свою** логику и контракты публичных API приложения.

## Ссылки

- https://rspec.info/documentation/
- https://github.com/rspec/rspec-rails
