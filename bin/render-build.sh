#!/usr/bin/env bash
# Сборка без Docker (Native Ruby на Render): указать в Build Command.
set -euo pipefail
bundle install
npm ci
npm run build:css
bundle exec rails assets:precompile
