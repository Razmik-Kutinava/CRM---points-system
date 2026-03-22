# Design System — CRM «Софт Альянс»

**Версия:** 1.1  
**Дата:** 22 марта 2026  
**Статус:** Утверждено для разработки фронтенда  
**Связанные документы:** [`docs/product/CRM-soft-alliance-mvp-v1-scope.md`](../product/CRM-soft-alliance-mvp-v1-scope.md), [`docs/product/SCREENS_SPEC.md`](../product/SCREENS_SPEC.md)

---

## 1. Цель документа

Дать полное, однозначное описание визуального языка продукта.  
Документ содержит:

- Цветовую палитру (основные, акцентные, статусные цвета)
- Типографику (шрифты, размеры, начертания, интерлиньяж)
- Компоненты (кнопки, карточки, таблицы, формы, модалки)
- Сетку и отступы
- Адаптивность (десктоп, планшет, мобильный)
- Анимации и переходы
- Примеры использования

Это единый источник истины для разработчиков и AI-агентов.

---

## 2. Цветовая палитра

### 2.1. Основные цвета

| Назначение | HEX | RGB | Tailwind класс | Использование |
|------------|-----|-----|----------------|---------------|
| Фон страницы | `#0F172A` | `rgb(15, 23, 42)` | `bg-slate-900` | Основной фон приложения |
| Фон карточек | `#1E293B` | `rgb(30, 41, 59)` | `bg-slate-800` | Карточки, панели, модалки |
| Фон элементов | `#0F172A` | `rgb(15, 23, 42)` | `bg-slate-900` | Поля ввода, кнопки в состоянии покоя |
| Границы | `#334155` | `rgb(51, 65, 85)` | `border-slate-700` | Рамки, разделители |

### 2.2. Акцентные цвета

| Назначение | HEX | RGB | Tailwind класс | Использование |
|------------|-----|-----|----------------|---------------|
| Основной акцент | `#FACC15` | `rgb(250, 204, 21)` | `bg-yellow-500` | Ключевые метрики, активные элементы |
| Акцент тёмный | `#EAB308` | `rgb(234, 179, 8)` | `bg-yellow-600` | Hover состояния, иконки |
| Акцент светлый | `#FDE047` | `rgb(253, 224, 71)` | `bg-yellow-300` | Выделение важных данных |

### 2.3. Цвета приоритетов

| Приоритет | HEX | RGB | Tailwind класс | Использование |
|-----------|-----|-----|----------------|---------------|
| Critical | `#EF4444` | `rgb(239, 68, 68)` | `bg-red-500` | Лиды с приоритетом 🔴 |
| High | `#FACC15` | `rgb(250, 204, 21)` | `bg-yellow-500` | Лиды с приоритетом 🟡 |
| Medium | `#10B981` | `rgb(16, 185, 129)` | `bg-emerald-500` | Лиды с приоритетом 🟢 |
| Low | `#6B7280` | `rgb(107, 114, 128)` | `bg-gray-500` | Лиды с приоритетом ⚪ |

### 2.4. Цвета статусов

| Статус | HEX | RGB | Tailwind класс | Использование |
|--------|-----|-----|----------------|---------------|
| Просрочено | `#EF4444` | `rgb(239, 68, 68)` | `bg-red-500` | Просроченные даты |
| Скоро дедлайн (<3 дня) | `#FACC15` | `rgb(250, 204, 21)` | `bg-yellow-500` | Дедлайн близко |
| Выполнено | `#10B981` | `rgb(16, 185, 129)` | `bg-emerald-500` | Завершённые задачи |
| Ошибка | `#EF4444` | `rgb(239, 68, 68)` | `bg-red-500` | Валидации, ошибки |

### 2.5. Цвета текста

| Назначение | HEX | RGB | Tailwind класс | Использование |
|------------|-----|-----|----------------|---------------|
| Основной текст | `#F1F5F9` | `rgb(241, 245, 249)` | `text-slate-100` | Заголовки, основной текст |
| Второстепенный | `#CBD5E1` | `rgb(203, 213, 225)` | `text-slate-300` | Подзаголовки, метаданные |
| Третичный | `#94A3B8` | `rgb(148, 163, 184)` | `text-slate-400` | Лейблы, подсказки |
| Акцентный | `#FACC15` | `rgb(250, 204, 21)` | `text-yellow-500` | Ключевые цифры, баллы |

---

## 3. Типографика

### 3.1. Шрифты

| Семейство | Использование | Подключение |
|-----------|---------------|-------------|
| `Inter` | Весь текст, интерфейс | Google Fonts / Tailwind по умолчанию |
| `JetBrains Mono` | Код, цифры (опционально) | Только для цифр в таблицах |

**Tailwind конфигурация:**

```javascript
// tailwind.config.js
module.exports = {
  theme: {
    fontFamily: {
      'sans': ['Inter', 'system-ui', '-apple-system', 'sans-serif'],
      'mono': ['JetBrains Mono', 'monospace'],
    }
  }
}
```

### 3.2. Размеры шрифтов

| Стиль | Размер | Tailwind класс | Вес | Использование |
|-------|--------|----------------|-----|---------------|
| H1 | 28px | `text-3xl` | 700 | Заголовок страницы |
| H2 | 20px | `text-xl` | 600 | Заголовки блоков |
| H3 | 18px | `text-lg` | 600 | Заголовки секций |
| Body large | 16px | `text-base` | 400 | Основной текст |
| Body | 14px | `text-sm` | 400 | Второстепенный текст |
| Small | 12px | `text-xs` | 400 | Метаданные, подсказки |
| Metric | 24px | `text-2xl` | 800 | Крупные цифры (выручка, баллы) |
| Metric small | 18px | `text-lg` | 700 | Цифры в таблицах |

### 3.3. Интерлиньяж и отступы

| Элемент | line-height | margin-bottom | Примечание |
|---------|-------------|---------------|------------|
| H1 | 1.2 | 24px | — |
| H2 | 1.3 | 20px | — |
| H3 | 1.4 | 16px | — |
| Body | 1.5 | 0 | — |
| Параграф | 1.5 | 16px | Между параграфами |

---

## 4. Компоненты

### 4.1. Кнопки

#### 4.1.1. Основная кнопка (Primary)

```html
<button class="bg-slate-800 hover:bg-slate-700 text-slate-100 font-semibold py-2 px-4 border border-slate-700 rounded-md transition-colors">
  Действие
</button>
```

**Состояния:**

- Normal: `bg-slate-800`, `border-slate-700`
- Hover: `bg-slate-700`
- Active: `bg-slate-900`
- Disabled: `opacity-50 cursor-not-allowed`

#### 4.1.2. Акцентная кнопка (Accent)

```html
<button class="bg-yellow-500 hover:bg-yellow-600 text-slate-900 font-semibold py-2 px-4 rounded-md transition-colors">
  Важное действие
</button>
```

#### 4.1.3. Второстепенная кнопка (Secondary)

```html
<button class="bg-transparent hover:bg-slate-800 text-slate-300 font-semibold py-2 px-4 border border-slate-700 rounded-md transition-colors">
  Отмена
</button>
```

#### 4.1.4. Кнопка с иконкой

```html
<button class="bg-slate-800 hover:bg-slate-700 text-slate-100 p-2 rounded-md transition-colors">
  <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path>
  </svg>
</button>
```

### 4.2. Карточки

#### 4.2.1. Базовая карточка

```html
<div class="bg-slate-800 border border-slate-700 rounded-lg p-6">
  <h3 class="text-lg font-semibold text-slate-100 mb-4">Заголовок</h3>
  <p class="text-sm text-slate-300">Содержимое</p>
</div>
```

#### 4.2.2. Карточка лида (в таблице)

```html
<tr class="border-b border-slate-800 hover:bg-slate-800/50 transition-colors">
  <td class="px-4 py-3">Зеробит</td>
  <td class="px-4 py-3">20 800 000 ₽</td>
  <td class="px-4 py-3"><span class="text-yellow-500 font-bold">⭐ 3256</span></td>
  <td class="px-4 py-3"><span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-red-500/20 text-red-400">critical</span></td>
</tr>
```

### 4.3. Таблицы

#### 4.3.1. Базовая таблица

```html
<div class="overflow-x-auto">
  <table class="min-w-full divide-y divide-slate-700">
    <thead class="bg-slate-800">
      <tr>
        <th class="px-4 py-3 text-left text-xs font-medium text-slate-400 uppercase tracking-wider">Колонка 1</th>
        <th class="px-4 py-3 text-left text-xs font-medium text-slate-400 uppercase tracking-wider">Колонка 2</th>
      </tr>
    </thead>
    <tbody class="bg-slate-900 divide-y divide-slate-800">
      <!-- строки -->
    </tbody>
  </table>
</div>
```

#### 4.3.2. Сортировка

- Клик на заголовок → меняется иконка сортировки
- Активная колонка: `text-yellow-500`

```html
<th class="px-4 py-3 text-left text-xs font-medium text-yellow-500 uppercase tracking-wider cursor-pointer hover:text-yellow-400">
  Сумма
  <svg class="inline w-3 h-3 ml-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
  </svg>
</th>
```

### 4.4. Формы

#### 4.4.1. Поле ввода (Input)

```html
<div class="space-y-1">
  <label class="block text-sm font-medium text-slate-300">Название поля</label>
  <input type="text" class="w-full bg-slate-800 border border-slate-700 rounded-md px-3 py-2 text-slate-100 focus:outline-none focus:ring-2 focus:ring-yellow-500 focus:border-transparent">
  <p class="text-xs text-slate-400">Подсказка</p>
</div>
```

#### 4.4.2. Селект (Select)

```html
<select class="w-full bg-slate-800 border border-slate-700 rounded-md px-3 py-2 text-slate-100 focus:outline-none focus:ring-2 focus:ring-yellow-500">
  <option>Вариант 1</option>
  <option>Вариант 2</option>
</select>
```

#### 4.4.3. Чек-бокс

```html
<label class="flex items-center space-x-3">
  <input type="checkbox" class="form-checkbox bg-slate-800 border-slate-700 text-yellow-500 focus:ring-yellow-500 rounded">
  <span class="text-sm text-slate-300">Установлен ЛПР</span>
</label>
```

#### 4.4.4. Текстовая область (Textarea)

```html
<textarea rows="3" class="w-full bg-slate-800 border border-slate-700 rounded-md px-3 py-2 text-slate-100 focus:outline-none focus:ring-2 focus:ring-yellow-500"></textarea>
```

### 4.5. Бейджи и статусы

#### 4.5.1. Бейдж приоритета

```html
<span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-red-500/20 text-red-400">
  🔴 critical
</span>
```

| Приоритет | Цвет фона | Цвет текста |
|-----------|-----------|-------------|
| critical | `bg-red-500/20` | `text-red-400` |
| high | `bg-yellow-500/20` | `text-yellow-400` |
| medium | `bg-emerald-500/20` | `text-emerald-400` |
| low | `bg-gray-500/20` | `text-gray-400` |

#### 4.5.2. Бейдж статуса

```html
<span class="inline-flex items-center px-2 py-1 rounded-md text-xs font-medium bg-slate-800 text-slate-300 border border-slate-700">
  КП отправлено
</span>
```

### 4.6. Балл и скоринг (визуальная система)

Цель: **сразу видно величину балла и место в топе**, без кричащих цветов — в рамках тёмной палитры и жёлтого акцента CRM.

#### 4.6.1. Топ‑3 на дашборде МОПа («Горячие лиды»)

- Карточки идут **слева направо** в порядке **убывания балла**: позиция **1** = лидер.
- **1 место:** более тёплый градиент (`from-slate-800` → `to-amber-950/35`), рамка `border-amber-400/45`, лёгкое свечение; крупная цифра балла (`text-3xl`, `text-amber-100`), бейдж ранга в круге с `ring-amber`.
- **2 место:** нейтральный «серебристый» акцент: `border-slate-400/35`, `ring-slate`, цифра `text-2xl`, `text-slate-50`.
- **3 место:** «бронзовый» оттенок без оранжевого крика: `border-orange-950/60`, `ring-amber-900`, цифра `text-2xl`, `text-amber-50/95`.
- В каждой карточке: подпись «Балл», **`tabular-nums`**, рядом приоритет с точкой (`priority_dot_class`).

#### 4.6.2. Балл в таблицах и списках

- Число в **компакт-капсуле** (`rounded-lg`, `ring-1`, `tabular-nums`): фон и кольцо зависят от **приоритета** лида (`critical` → красный, `high` → янтарный, `medium` → изумрудный, `low` → сланцевый).
- Хелпер: `score_pill_classes(lead)` в `ApplicationHelper`.

#### 4.6.3. Карточка лида (hero-блок балла)

- Правый столбец: блок «Балл» крупно (`text-4xl`, `font-bold`, `text-amber-100`), рядом приоритет и цветная точка.
- Партиал: `app/views/application/_score_hero.html.erb`, рендер: `render "application/score_hero", score:, priority:`.

#### 4.6.4. Принципы

- Всегда **`tabular-nums`** для баллов и сумм в метриках — цифры не «пляшут».
- Не смешивать топ‑3 с бейджами приоритета одним стилем: топ = **позиция в рейтинге**, капсула = **сегмент приоритета** по правилам скоринга.
- **Карточка 1-го места** в топ‑3: обязательна **светлая рамка** (`border-slate-400/45`) + **кольцо** (`ring-amber`), чтобы не сливаться с фоном.

#### 4.6.5. Русский интерфейс (МОП / РОП)

В БД и API могут храниться английские коды (`critical`, `open`, `call`). **На экране** для пользователей — русские подписи:

| Код | Подпись |
|-----|---------|
| Приоритет лида | Критический, Высокий, Средний, Низкий |
| Статус задачи | Открыта, Выполнена, Отменена |
| Тип контакта | Звонок, Встреча, Письмо, Другое |
| Событие версии | Создание, Изменение, Удаление |

Хелперы: `priority_label_ru`, `task_status_label_ru`, `communication_type_label_ru`, `paper_trail_event_label_ru`, `lead_version_field_label_ru` в `ApplicationHelper`.

### 4.7. Модальные окна

```html
<div class="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
  <div class="bg-slate-800 border border-slate-700 rounded-lg w-full max-w-md p-6">
    <h3 class="text-lg font-semibold text-slate-100 mb-4">Заголовок</h3>
    <div class="mb-6">
      <!-- содержимое -->
    </div>
    <div class="flex justify-end space-x-3">
      <button class="px-4 py-2 text-sm text-slate-300 hover:text-slate-100">Отмена</button>
      <button class="px-4 py-2 bg-yellow-500 text-slate-900 rounded-md hover:bg-yellow-600">Подтвердить</button>
    </div>
  </div>
</div>
```

### 4.8. Уведомления (Toasts)

```html
<div class="fixed bottom-4 right-4 bg-slate-800 border border-slate-700 rounded-lg shadow-lg p-4 max-w-sm animate-slide-up">
  <div class="flex items-start">
    <div class="flex-shrink-0">
      <svg class="w-5 h-5 text-emerald-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
      </svg>
    </div>
    <div class="ml-3">
      <p class="text-sm text-slate-100">Успешно сохранено</p>
    </div>
  </div>
</div>
```

---

## 5. Сетка и отступы

### 5.1. Контейнеры

| Ширина | Tailwind класс | Использование |
|--------|----------------|---------------|
| Максимальная | `max-w-7xl mx-auto` | Основной контейнер |
| Узкий | `max-w-3xl mx-auto` | Формы, карточки |
| Полная | `w-full` | Таблицы, панели |

### 5.2. Отступы

| Размер | Tailwind класс | Значение (px) | Использование |
|--------|----------------|---------------|---------------|
| xs | `p-2` / `m-2` | 8px | Мелкие отступы внутри элементов |
| sm | `p-3` / `m-3` | 12px | Отступы между карточками |
| md | `p-4` / `m-4` | 16px | Основные отступы |
| lg | `p-6` / `m-6` | 24px | Крупные отступы, паддинги карточек |
| xl | `p-8` / `m-8` | 32px | Отступы между секциями |

### 5.3. Гриды

#### 5.3.1. Основной грид

```html
<div class="grid grid-cols-1 lg:grid-cols-2 xl:grid-cols-3 gap-6">
  <!-- элементы -->
</div>
```

#### 5.3.2. Дашборд (2 колонки)

```html
<div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
  <div>Левая колонка</div>
  <div>Правая колонка</div>
</div>
```

---

## 6. Адаптивность

### 6.1. Breakpoints

| Breakpoint | Tailwind префикс | Ширина | Использование |
|------------|------------------|--------|---------------|
| Mobile | `sm:` | <640px | Телефоны |
| Tablet | `md:` | 640px–768px | Планшеты портрет |
| Desktop | `lg:` | 768px–1024px | Планшеты ландшафт, маленькие ноутбуки |
| Large | `xl:` | 1024px+ | Десктопы |

### 6.2. Мобильная навигация

```html
<!-- Десктоп: горизонтальное меню -->
<div class="hidden lg:flex space-x-4">
  <a href="/" class="text-slate-300 hover:text-yellow-500">Дашборд</a>
  <a href="/leads" class="text-slate-300 hover:text-yellow-500">Лиды</a>
</div>

<!-- Мобильный: гамбургер -->
<div class="lg:hidden">
  <button class="p-2 text-slate-300">☰</button>
</div>
```

### 6.3. Таблицы на мобильных

```html
<div class="overflow-x-auto -mx-4 px-4">
  <table class="min-w-[640px] md:min-w-full">
    <!-- содержимое -->
  </table>
</div>
```

### 6.4. Карточки на мобильных

```html
<div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-4">
  <!-- карточки продуктов -->
</div>
```

---

## 7. Анимации и переходы

### 7.1. Базовые переходы

```css
.transition-colors {
  transition-property: background-color, border-color, color;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}

.transition-all {
  transition-property: all;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 200ms;
}
```

### 7.2. Появление элементов

```css
@keyframes fade-in {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.animate-fade-in {
  animation: fade-in 0.3s ease-out;
}
```

### 7.3. Hover эффекты

- Кнопка: `hover:bg-slate-700` + `transition-colors`
- Карточка: `hover:border-yellow-500/50` + `hover:shadow-lg`
- Строка таблицы: `hover:bg-slate-800/50`

### 7.4. Inline-редактирование

```css
@keyframes highlight {
  0% { background-color: rgba(250, 204, 21, 0.2); }
  100% { background-color: transparent; }
}

.highlight {
  animation: highlight 1s ease-out;
}
```

---

## 8. Компоненты в действии (примеры)

### 8.1. Дашборд МОПа

```html
<div class="space-y-6">
  <!-- Метрики -->
  <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
    <div class="bg-slate-800 border border-slate-700 rounded-lg p-4">
      <div class="text-sm text-slate-400">Активных лидов</div>
      <div class="text-2xl font-bold text-slate-100">12</div>
    </div>
    <div class="bg-slate-800 border border-slate-700 rounded-lg p-4">
      <div class="text-sm text-slate-400">Сумма в работе</div>
      <div class="text-2xl font-bold text-yellow-500">8.5М ₽</div>
    </div>
  </div>

  <!-- Горячие лидеры -->
  <div class="bg-slate-800 border border-slate-700 rounded-lg p-6">
    <h2 class="text-lg font-semibold text-slate-100 mb-4">🔥 Горячие лидеры</h2>
    <div class="space-y-3">
      <div class="flex items-center justify-between p-3 bg-slate-900 rounded-lg border-l-4 border-red-500">
        <div>
          <div class="font-medium text-slate-100">Зеробит</div>
          <div class="text-sm text-slate-400">След. шаг: Выставить счет (25.03)</div>
        </div>
        <div class="text-right">
          <div class="text-lg font-bold text-yellow-500">20.8М ₽</div>
          <div class="text-xs text-slate-400">⭐ 3256 баллов</div>
        </div>
      </div>
    </div>
  </div>

  <!-- Таблица лидов -->
  <div class="bg-slate-800 border border-slate-700 rounded-lg overflow-hidden">
    <div class="overflow-x-auto">
      <table class="min-w-full">
        <thead class="bg-slate-900">
          <tr>
            <th class="px-4 py-3 text-left text-xs font-medium text-slate-400 uppercase">Компания</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-slate-400 uppercase">Сумма</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-slate-400 uppercase">Баллы</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-slate-400 uppercase">Приоритет</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-700">
          <tr class="hover:bg-slate-800/50 transition-colors">
            <td class="px-4 py-3 text-slate-100">Зеробит</td>
            <td class="px-4 py-3 text-slate-100">20 800 000 ₽</td>
            <td class="px-4 py-3"><span class="text-yellow-500 font-bold">⭐ 3256</span></td>
            <td class="px-4 py-3"><span class="inline-flex px-2 py-1 rounded-full text-xs bg-red-500/20 text-red-400">critical</span></td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</div>
```

---

## 9. Tailwind конфигурация

```javascript
// tailwind.config.js
module.exports = {
  content: [
    './app/views/**/*.{html,erb,haml}',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/assets/stylesheets/**/*.css'
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          900: '#0F172A',
          800: '#1E293B',
          700: '#334155',
        },
        accent: {
          500: '#FACC15',
          600: '#EAB308',
          300: '#FDE047',
        },
        status: {
          critical: '#EF4444',
          high: '#FACC15',
          medium: '#10B981',
          low: '#6B7280',
        }
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
        mono: ['JetBrains Mono', 'monospace'],
      },
      animation: {
        'fade-in': 'fade-in 0.3s ease-out',
        'slide-up': 'slide-up 0.3s ease-out',
        'highlight': 'highlight 1s ease-out',
      },
      keyframes: {
        'fade-in': {
          '0%': { opacity: '0', transform: 'translateY(10px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        'slide-up': {
          '0%': { opacity: '0', transform: 'translateY(20px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        'highlight': {
          '0%': { backgroundColor: 'rgba(250, 204, 21, 0.2)' },
          '100%': { backgroundColor: 'transparent' },
        },
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography'),
  ],
}
```

**Примечание:** в проекте Rails 8 может использоваться связка `tailwindcss-rails` — путь к конфигу и синтаксис см. в официальной документации гема; логика токенов и `extend` остаётся той же.

---

## 10. Заключение

Дизайн-система обеспечивает:

- **Единообразие** во всех интерфейсах
- **Быструю разработку** через Tailwind классы
- **Адаптивность** под все устройства
- **Понятную иерархию** через цвета и типографику
- **Обратную связь** через анимации и переходы

Все компоненты готовы к использованию в разработке. Любые изменения должны проходить через обновление этого документа.
