# Tailwind CDN, Devise и 422 в консоли (март 2026)

Кратко: что наблюдалось локально, почему так, что сделано в репозитории.

---

## 1. Предупреждение `cdn.tailwindcss.com should not be used in production`

| | |
|--|--|
| **Симптом** | В консоли браузера предупреждение от скрипта Tailwind Play CDN. |
| **Причина** | Рантайм-скрипт с `cdn.tailwindcss.com` предназначен для прототипирования, не для production. |
| **Исправление** | CDN убран из `app/views/layouts/application.html.erb`. Стили собираются **Tailwind CLI v3** (Node): входной файл `app/assets/tailwind/input.css`, выход `app/assets/builds/tailwind.css`, конфиг `tailwind.config.js`. Команда: **`npm run build:css`** (после `npm install`). Собранный `tailwind.css` коммитится в репозиторий, чтобы деплой не требовал Node. |

---

## 2. `users/sign_in` — HTTP 422 (Unprocessable Content) в Network

| | |
|--|--|
| **Симптом** | При отправке формы входа (и иногда других форм) в консоли «Failed to load resource: 422», статус **422**. |
| **Причина** | **Turbo** перехватывает POST; при ответе Devise с **422** (ошибка аутентификации / unprocessable) драйвер показывает запрос как неуспешный. Поведение сочетается с Rails 8 + Devise + Turbo без отключения Turbo на форме. |
| **Исправление** | На формах Devise (`sessions/new`, `passwords/new`) добавлено **`html: { data: { turbo: false } }`**, чтобы отправка шла обычным полноценным запросом. Аналогично на форме **настроек** (`settings/show`), где 422 возможен при ошибке сохранения. |

---

## 3. Настройки (JSON) — «не сохраняется» и 422

| | |
|--|--|
| **Симптом** | После «Сохранить» на `/settings` — 422 или непонятное сообщение. |
| **Причины** | (1) Невалидный JSON в текстовом поле. (2) Ошибки валидации модели `Setting` без вывода в flash. (3) Turbo + 422 как в п.2. (4) `form_with model: @setting` + поля `setting[weights_json]` — лишние скрытые поля от модели и strong params без `permit` для `*_json`. (5) Prefetch Turbo по ссылке «Настройки» в шапке. |
| **Исправление** | Форма без `model:` — только `form_with url: setting_path, method: :patch`, поля через `text_area_tag "setting[...]"`, в `html` — `data: { turbo: false }`, `autocomplete: "off"`. В контроллере — `params.require(:setting).permit(:weights_json, …)` и `deep_stringify_keys` после `JSON.parse` для jsonb. Кнопка «Сохранить» с `data-disable-with`. Ссылка «Настройки» в навигации — `data: { turbo_prefetch: false }`. Опционально meta `turbo-cache-control` на странице. Явные **flash** при ошибках. |
| **Эволюция (после)** | Вместо сырых JSON — **нормальный UI**: секции «Веса», «SLA», «Вероятности по статусам», «Уведомления»; `SettingsHelper` с подписями полей; `permit` вложенных ключей; `cross_sell_rules` при сохранении не затирается. |

---

## Связанные файлы

- Layout: `app/views/layouts/application.html.erb`
- Devise: `app/views/devise/sessions/new.html.erb`, `app/views/devise/passwords/new.html.erb`
- Настройки: `app/views/settings/show.html.erb`, `app/controllers/settings_controller.rb`, `app/helpers/settings_helper.rb`
- Сборка CSS: `package.json`, `app/assets/tailwind/input.css`, `tailwind.config.js`, `app/assets/builds/tailwind.css`

---

## Общая документация по фронту

См. также [`docs/frontend/FRONTEND_IMPLEMENTATION_2026-03.md`](../frontend/FRONTEND_IMPLEMENTATION_2026-03.md).
