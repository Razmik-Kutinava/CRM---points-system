# Hotwire (Turbo + Stimulus)

## Версия

**Turbo** 8.x (поставляется с `turbo-rails` в связке с Rails 8), **Stimulus** 3.x (`stimulus-rails`). Точные версии — из `Gemfile.lock` после `bundle install`.

## Назначение

Hotwire — подход к «реактивному» веб-интерфейсу без обязательного SPA: **Turbo** ускоряет навигацию и обновляет фрагменты страницы по HTML с сервера; **Stimulus** добавляет небольшие JS-поведения к HTML через контроллеры и data-атрибуты.

## Почему используется в Rails-проектах

Совпадает с философией Rails: основной рендер на сервере, минимум клиентского состояния, один язык шаблонов (ERB и т.д.). Меньше сложности сборки и версионирования API, чем у типичного React/Vue SPA, при этом UX близок к одностраничному за счёт Turbo Frames и Streams.

## Типичные сценарии использования

1. **Turbo Drive** — быстрые переходы между страницами без полной перезагрузки.
2. **Turbo Frames** — частичное обновление списков, модалок, вложенных форм.
3. **Stimulus** — переключатели, автокомплит, копирование в буфер, интеграция с небольшими сторонними скриптами.

## Взаимодействие с другими компонентами стека

- **Rails** — контроллеры отдают HTML (или Turbo Stream ответы); `respond_to` для форматов.
- **Tailwind** — классы в тех же шаблонах; без конфликта с Stimulus.
- **Devise** — формы входа и сброса пароля работают с Turbo при корректных редиректах и flash.
- **Sidekiq** — прогресс долгих задач можно обновлять через Turbo Streams с Action Cable при необходимости.
- **RSpec** — системные тесты (Capybara) проверяют поведение Turbo-навигации.

## Ограничения и альтернативы

Сложные клиентские состояния (настольные IDE в браузере, тяжёлые графики с локальным состоянием) часто проще в **React/Vue/Svelte**. Полный отказ от Turbo в пользу SPA — другая архитектура API и деплоя. В данном стеке **Hotwire** — основа фронтенда; переход на SPA или смешанный режим требует согласования.

## Минимальный пример

```erb
<%# app/views/posts/show.html.erb %>
<%= turbo_frame_tag "post" do %>
  <h1><%= @post.title %></h1>
  <%= link_to "Edit", edit_post_path(@post), data: { turbo_frame: "_top" } %>
<% end %>
```

```javascript
// app/javascript/controllers/hello_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["name"]

  greet() {
    alert(`Hello, ${this.nameTarget.value}!`)
  }
}
```

```html
<div data-controller="hello">
  <input data-hello-target="name" type="text" />
  <button data-action="click->hello#greet">Greet</button>
</div>
```

## Лучшие практики

1. Держать Stimulus-контроллеры **маленькими**; тяжёлую логику не дублировать на клиенте — запрашивать с сервера.
2. Явно помечать формы и ссылки, где нужен **полный перезагрузочный** сценарий (`data-turbo="false"`), если сторонние скрипты несовместимы с Turbo.
3. Для потоковых обновлений использовать **Turbo Streams** и согласованные partial-имена; избегать разрастания inline-скриптов.

## Ссылки

- https://turbo.hotwired.dev/
- https://stimulus.hotwired.dev/
- https://github.com/hotwired/turbo-rails
