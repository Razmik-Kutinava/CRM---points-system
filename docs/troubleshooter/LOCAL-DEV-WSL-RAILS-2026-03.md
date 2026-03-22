# Локальная разработка (WSL + Windows): инциденты и исправления (март 2026)

**Статус:** зафиксировано после того, как локально удалось поднять `bin/rails server` и устранить типовые ошибки.  
**Среда:** WSL (Linux, `aarch64-linux`), Ruby через rbenv или mise, проект на диске Windows (`/mnt/c/...`), при необходимости — PostgreSQL в Docker из репозитория.

Ниже — **что наблюдалось**, **почему так**, **что изменили в коде/конфиге**. Детальные инструкции по rbenv см. в [`WSL-RUBY-RBENV.md`](WSL-RUBY-RBENV.md).

---

## 1. `rbenv: version 'ruby-3.4.5' is not installed`

| | |
|--|--|
| **Симптом** | После `rails s` в WSL rbenv сообщает, что версия из `.ruby-version` не установлена. |
| **Причина** | В `.ruby-version` была зафиксирована **3.4.5**, а в rbenv пользователя были другие версии (например **3.4.8**). |
| **Исправление** | Обновлён **`.ruby-version`** на **`3.4.8`** (патч, уже доступный в rbenv). В **`Gemfile`** добавлено **`ruby "~> 3.4.5"`**, чтобы допускались любые патчи 3.4.x (и WSL, и Windows RubyInstaller). |

---

## 2. Binstubs: `#!/usr/bin/env ruby.exe` в WSL не работает

| | |
|--|--|
| **Симптом** | В WSL при запуске `bin/rails` — ошибки вроде «`ruby.exe` not found» или неверный интерпретатор. |
| **Причина** | Шебанг в binstub'ах был заточен под **Windows** (`ruby.exe`). В Linux такого бинарника в PATH нет. |
| **Исправление** | В затронутых файлах в **`bin/`** (`rails`, `rake`, `setup`, `dev`, `ci`, `thrust`, `rubocop`, `brakeman`, `bundler-audit`) шебанг заменён на **`#!/usr/bin/env ruby`**. |

---

## 3. «Could not find … in locally installed gems» при `rails s` / иногда при `bin/rails`

| | |
|--|--|
| **Симптом** | Длинный список отсутствующих гемов (`sqlite3-aarch64-linux-gnu`, `devise`, …), рекомендация `bundle install`. |
| **Причины (несколько)** | (1) Команда **`rails s`** вызывает **глобальный** `rails`, а не набор гемов из **`Gemfile.lock`** — нужен **`bin/rails`** или **`bundle exec`**. (2) После работы в Windows гемы под Linux не установлены — нужен **`bundle install` в WSL**. (3) В WSL из окружения подмешиваются **`GEM_HOME` / `GEM_PATH`** от **RubyInstaller на Windows** — Bundler ищет гемы не в каталоге Linux-Ruby. |
| **Исправление** | В **`config/boot.rb`** перед `require "bundler/setup"` при наличии **`WSL_DISTRO_NAME`** сбрасываются **`GEM_HOME`**, **`GEM_PATH`**, **`GEM_ROOT`**, чтобы Bundler использовал корректные пути (например rbenv/mise под Linux). Документировано: всегда **`bundle install`** в той среде, где запускаешь сервер, и запуск через **`bin/rails server`**. |

*Попытка зафиксировать `BUNDLE_PATH=vendor/bundle` на `/mnt/c/` откатана: на drvfs возможны ошибки ввода-вывода (EIO); по умолчанию оставлена установка гемов в пользовательский каталог инструмента (rbenv/mise).*

---

## 4. PostgreSQL: `fe_sendauth: no password supplied` / `password authentication failed for user "postgres"`

| | |
|--|--|
| **Симптом** | `ActiveRecord::DatabaseConnectionError`, `PG::ConnectionBad`, отказ в аутентификации для пользователя **`postgres`**. |
| **Причины** | (1) Пароль не передавался в конфиге. (2) Приложение отправляло пароль по умолчанию **`postgres`**, а на **`127.0.0.1:5432`** отвечал **другой** экземпляр PostgreSQL (например из **apt** в WSL), у роли **`postgres`** — **другой** пароль; либо поднят не тот сервис (не контейнер из **`docker-compose.yml`**). |
| **Исправление** | Добавлен **`dotenv-rails`** (development/test), в **`config/database.yml`** для development/test задан дефолт пароля **`postgres`** там, где это уместно; в **`.env.example`** описаны переменные. Для development добавлена ветка: при непустой **`DATABASE_URL`** используется **она** (удобно задать логин, пароль и БД одной строкой, в т.ч. под Docker). Обновлены **`.gitignore`** (игнор `.env`, но не шаблон). |

Рекомендуемый сценарий под репозиторий: **`docker compose up -d`** и в **`.env`** строка вида  
`DATABASE_URL=postgresql://postgres:postgres@127.0.0.1:5432/crm_soft_alliance_development`  
(если порт 5432 занят системным Postgres — остановить сервис или согласовать порт).

---

## Сводка изменённых / затронутых файлов

| Файл | Назначение правок |
|------|-------------------|
| `.ruby-version` | Версия Ruby, совпадающая с установленной в WSL (3.4.8). |
| `Gemfile` | `ruby "~> 3.4.5"`, `gem "dotenv-rails"`. |
| `Gemfile.lock` | Пересобран при `bundle install` (зависимости). |
| `config/boot.rb` | Сброс GEM_* в WSL перед Bundler. |
| `config/database.yml` | Пароли по умолчанию для dev/test; опциональный **`DATABASE_URL`** для development. |
| `.env.example` | Описание `DATABASE_*`, `DATABASE_URL`, Docker. |
| `.gitignore` | `.env`, при необходимости `vendor/bundle`. |
| `bin/rails` и др. в `bin/` | Шебанг `ruby` вместо `ruby.exe`. |
| `README.md` | Запуск через `bin/rails`, `db:prepare`. |
| `test/BACKEND_TESTING_GUIDE.md` | Ссылка на troubleshooting. |
| `docs/troubleshooter/WSL-RUBY-RBENV.md` | Расширенные пояснения по WSL, гемам, Postgres. |

---

## Минимальный чек-лист после клона (WSL)

1. Установить Ruby из **`.ruby-version`**, в каталоге проекта: **`bundle install`**.  
2. Скопировать **`.env.example` → `.env`**, задать **`DATABASE_URL`** или **`DATABASE_PASSWORD`** под свой Postgres / Docker.  
3. **`bin/rails db:prepare`**  
4. **`bin/rails server`** (не голый `rails s`).

---

**Дата фиксации:** 22 марта 2026  

---

## См. также

- Tailwind (без CDN), Devise, Turbo и 422 в консоли: [`TAILWIND-DEVISE-TURBO-2026-03.md`](TAILWIND-DEVISE-TURBO-2026-03.md)
