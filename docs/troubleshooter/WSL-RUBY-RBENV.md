# WSL: Ruby (rbenv) и запуск `rails server`

**Дата:** 22 марта 2026  
**Контекст:** версия Ruby в **`.ruby-version`**; в WSL — **rbenv**.

## «Could not find … in locally installed gems» (и при `bin/rails server`)

### 1) Всегда через Bundler

Команда **`rails s`** вызывает глобальный `rails` **без** привязки к `Gemfile.lock`. Используйте **`bin/rails server`** или **`bundle exec rails server`**.

После клона или смены ветки в **той же среде**, где запускаете сервер (в WSL — отдельно от Windows):

```bash
cd "/path/to/CRM - points system"
bundle install
bin/rails server
```

### 2) GEM_HOME / GEM_PATH от Windows в WSL

Интеграция WSL подмешивает в окружение переменные **GEM_HOME** / **GEM_PATH** от **RubyInstaller на Windows**. Тогда Bundler ищет гемы не в `~/.rbenv/...` (Linux), а в «чужом» каталоге и выдаёт тот же список отсутствующих гемов.

В проекте в **`config/boot.rb`** перед `bundler/setup` сбрасываются эти переменные, если задано **`WSL_DISTRO_NAME`**. Дополнительно в интерактивной оболочке можно один раз выполнить:

```bash
unset GEM_HOME GEM_PATH GEM_ROOT
bundle install
bin/rails server
```

### 3) Проект только на диске Windows (`/mnt/c/...`)

Если **`bundle install`** в WSL падает с **EIO** на `vendor/bundle` — не задавайте `BUNDLE_PATH` в каталог на `/mnt/c/`; гемы должны ставиться в домашний каталог rbenv (по умолчанию). При постоянных сбоях перенесите репозиторий в файловую систему Linux, например **`~/projects/...`**.

## Типичная ошибка

```text
rbenv: version `…' is not installed (set by …/.ruby-version)
```

**Смысл:** в rbenv нет той версии Ruby, которая указана в `.ruby-version`.

## Что сделать

### Вариант A — поставить нужную версию

```bash
cd "$(rbenv root)/plugins/ruby-build" && git pull && cd -
sudo apt update && sudo apt install -y build-essential libssl-dev libreadline-dev zlib1g-dev \
  libyaml-dev libffi-dev libgdbm-dev libdb-dev libsqlite3-dev
rbenv install 3.4.8   # или версия из .ruby-version
cd "/path/to/CRM - points system"
rbenv rehash
ruby -v
```

### Вариант B — версия уже есть в rbenv

Проверка:

```bash
rbenv versions
```

Если нужная строка есть (например `3.4.8`), достаточно совпадения с **`.ruby-version`** в корне репозитория. При расхождении либо обновите `.ruby-version` под установленный патч (как в репозитории для WSL с уже установленным 3.4.8), либо установите ровно ту версию, что в файле.

### Дальше (зависимости и сервер)

```bash
cd "/path/to/CRM - points system"
gem install bundler   # при необходимости
bundle install
bin/rails db:prepare  # или db:create db:migrate db:seed по ситуации
bin/rails server
```

Интерактивная оболочка должна подхватывать rbenv (через `~/.bashrc`). В **неинтерактивном** скрипте иногда нужно:

```bash
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init - bash)"
```

## Binstubs `bin/rails` и WSL

Если в первой строке `bin/rails`, `bin/rake` и др. указано `#!/usr/bin/env ruby.exe`, в WSL команды не стартуют (ищется несуществующий `ruby.exe`). В репозитории используется переносимый шебанг `#!/usr/bin/env ruby` — он подходит и для Windows RubyInstaller, и для rbenv в Linux/WSL.

После `bundle binstubs` на Windows иногда снова появляется `ruby.exe`; при работе в WSL проверьте первую строку `bin/rails`.

## PostgreSQL из WSL

| Ошибка | Что сделать |
|--------|-------------|
| `fe_sendauth: no password supplied` | В development/test по умолчанию подставляется пароль `postgres` (см. `config/database.yml`). Добавьте `gem dotenv-rails` уже в проекте — скопируйте `.env.example` → `.env` и при необходимости поправьте `DATABASE_*`. |
| `FATAL: password authentication failed for user "postgres"` | На `127.0.0.1:5432` отвечает **не** тот Postgres, что в `docker-compose` (часто установленный через `apt`), с **другим** паролем. Варианты: (1) `docker compose up -d` и в `.env` строка `DATABASE_URL=postgresql://postgres:postgres@127.0.0.1:5432/crm_soft_alliance_development`; (2) остановить локальный сервис: `sudo service postgresql stop`, затем снова Docker; (3) задать реальный пароль в `DATABASE_PASSWORD` или полный `DATABASE_URL`; (4) выровнять пароль роли: `sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'postgres';"` (только dev). |
| Нет Postgres | `docker compose up -d` в корне проекта или установка PostgreSQL в WSL — см. `test/BACKEND_TESTING_GUIDE.md` (§ 2). |

## Связь с документацией по тестам

Предусловия и БД: `test/BACKEND_TESTING_GUIDE.md` (§ 2).
