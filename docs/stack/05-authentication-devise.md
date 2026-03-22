# Devise

## Версия

**Devise 4.9.x** (совместим с Rails 8; точный патч — по `Gemfile.lock`).

## Назначение

Devise — модульная аутентификация для Rails: регистрация, вход/выход, сброс и смена пароля, подтверждение e-mail, блокировки, трекаемые поля и интеграция с Warden под капотом.

## Почему используется в Rails-проектах

Снижает время на типовые сценарии аутентификации по сравнению с самописным решением на чистом `has_secure_password`. Большое сообщество, статьи и совместимость с OmniAuth для соц-логина при необходимости.

## Типичные сценарии использования

1. **Сессионный вход** для HTML-приложения с куками.
2. **Токены/API** — через дополнения (`devise_token_auth` и др.) или кастомные стратегии; базовый Devise ориентирован на веб-сессии.
3. **Роли** — часто дополняют Pundit, CanCanCan или самописными полями на `User`.

## Взаимодействие с другими компонентами стека

- **Rails** — `before_action :authenticate_user!`, хелпер `current_user`, маршруты `devise_for`.
- **Hotwire** — после логина важны корректные **redirect** и flash; при проблемах с Turbo иногда используют `data-turbo="false"` на форме входа (зависит от версий и кастомизаций).
- **PostgreSQL** — модель `User` и таблицы сессий/токенов при соответствующих модулях.
- **Sidekiq** — фоновые письма (сброс пароля) через Action Mailer + Active Job.
- **RSpec** — `Devise::Test::IntegrationHelpers` и factory для пользователей.

## Ограничения и альтернативы

Devise «тяжёлее» минимальных решений; для API-only иногда выбирают **Rodauth**, **JWT + Doorkeeper** (OAuth), чистый **has_secure_password** с меньшей магией. Смена гема аутентификации затрагивает всё приложение. В стеке зафиксирован **Devise**; замена или гибрид с IdP (Keycloak, Auth0) — по согласованию.

## Минимальный пример

```ruby
# app/models/user.rb
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
end
```

```ruby
# config/routes.rb
Rails.application.routes.draw do
  devise_for :users
  root to: "home#index"
end
```

```ruby
# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :authenticate_user!, except: [:public_action]
end
```

## Лучшие практики

1. Не хранить секреты в репозитории; `secret_key_base` и ключи шифрования — через ENV/секреты оркестратора.
2. Включить **задержку и лимиты** на неудачные входы (rack-attack или модуль `:lockable`/кастом).
3. Явно решить политику **подтверждения e-mail** и паролей для production.

## Ссылки

- https://github.com/heartcombo/devise
- https://github.com/heartcombo/devise/wiki
