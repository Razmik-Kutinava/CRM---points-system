# Tailwind CSS

## Версия

**Tailwind CSS 4.x** (с gem `tailwindcss-rails` или официальной интеграцией CLI — зафиксировать способ в репозитории).

## Назначение

Tailwind — utility-first CSS-фреймворк: стили задаются готовыми классами в разметке (отступы, типографика, flex/grid, цвета), с JIT-компиляцией итогового CSS и возможностью расширения темы.

## Почему используется в Rails-проектах

Быстрая вёрстка без переключения между файлами компонентов и отдельными блоками CSS; предсказуемый дизайн-токены через конфиг. Хорошо сочетается с ERB/partials и ViewComponent: классы остаются в шаблонах или оборачиваются в helper/компонент.

## Типичные сценарии использования

1. **Сетка и адаптив** — `sm:`, `md:`, `lg:` для брейкпоинтов.
2. **Формы и кнопки** — единый набор утилит для состояний `focus:`, `disabled:`.
3. **Тёмная тема** — `dark:` при настройке `darkMode` в конфиге.

## Взаимодействие с другими компонентами стека

- **Rails** — классы в `.html.erb`, helpers, ViewComponent; ассеты через Propshaft/Sprockets или внешняя сборка.
- **Hotwire** — без конфликта: Stimulus не требует CSS-in-JS.
- **Docker / CI** — шаг сборки assets должен включать `tailwindcss` (или gem, который вызывает бинарь).
- **RSpec** — визуальные регрессии опционально (Percy и т.д.), не часть базового стека.

## Ограничения и альтернативы

Разметка может стать **шумной** из длинных списков классов — смягчают компонентами или `@apply` точечно. **Bootstrap** быстрее для прототипов с готовыми компонентами; **BEM/SCSS** — если дизайн-система строго отдельна от HTML. **Tailwind** выбран как стандарт; замена на другой подход к стилям — по согласованию.

## Минимальный пример

```erb
<button type="submit"
        class="inline-flex items-center rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-sm hover:bg-indigo-500 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600">
  Save
</button>
```

```javascript
// tailwind.config.js (фрагмент) — при использовании JS-конфига
export default {
  content: [
    "./app/views/**/*.html.erb",
    "./app/helpers/**/*.rb",
    "./app/javascript/**/*.js",
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
```

## Лучшие практики

1. Выносить повторяющиеся комбинации в **partial/ViewComponent** или дизайн-токены в `theme.extend`.
2. Не отключать **preflight** без понимания последствий для типографики и форм.
3. В продакшене всегда **минифицированный** CSS и корректный `content` путей, чтобы не тащить лишние утилиты.

## Ссылки

- https://tailwindcss.com/docs
- https://github.com/rails/tailwindcss-rails
