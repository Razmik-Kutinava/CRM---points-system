# Примеры данных для CRM

## 1. USERS (пользователи)

```sql
-- РОП (руководитель)
INSERT INTO users (name, email, encrypted_password, role, monthly_revenue_plan, created_at, updated_at)
VALUES 
('Елена Максименко', 'elena@softaliance.ru', '$2a$12$encrypted...', 1, 5000000, NOW(), NOW());

-- МОПы (менеджеры)
INSERT INTO users (name, email, encrypted_password, role, monthly_revenue_plan, created_at, updated_at)
VALUES 
('Алтэя', 'altea@softaliance.ru', '$2a$12$encrypted...', 0, 1500000, NOW(), NOW()),
('Тимур', 'timur@softaliance.ru', '$2a$12$encrypted...', 0, 1500000, NOW(), NOW()),
('Раз мик', 'razmik@softaliance.ru', '$2a$12$encrypted...', 0, 2000000, NOW(), NOW());
```

---

## 2. LEADS (примеры лидов в разных статусах)

### Пример 1: Крупная сделка, почти закрыта
```sql
INSERT INTO leads (
  company, lpr, amount, status, responsible_id,
  next_step, next_date,
  paid_amount, expected_payment_date,
  lpr_established, assortment_agreed, price_agreed, terms_agreed, 
  payment_terms_agreed, security_passed, rebate_agreed, 
  contract_signed, invoice_issued,
  kp_sent, contract_sent, contract_signed_doc,
  abcd_classification, source,
  deal_created_date, close_probability,
  score, priority,
  created_at, updated_at
)
VALUES (
  'Зеробит (серверы)', 'Александр Козлов', 20800000, 'Договор подписан', 1,
  'Выставить счет и отгрузить лицензии', '2025-03-25',
  0, '2025-04-01',
  TRUE, TRUE, TRUE, TRUE, 
  TRUE, TRUE, TRUE, 
  TRUE, FALSE,
  TRUE, TRUE, TRUE,
  'A', 'Входящий',
  '2025-02-15', 70,
  450, 'critical',
  NOW(), NOW()
);
```

**Расчет score:**
- Статус "Договор подписан" = 20
- Апрувы (8 × true): 5 + 8 + 12 + 10 + 10 + 12 + 8 + 20 = 85
- Планирование: next_step (15) + next_date (8) = 23
- Базовые = 20 + 85 + 23 = 128
- Множитель масштаба = 1 + (20800000 / 100000) × 0.1 = 1 + 20.8 = 21.8
- ABCD множитель (A) = 1.5
- С учетом множителей = 128 × 21.8 × 1.5 = 4187
- Бонус за деньги = 0 (не оплачено)
- Штрафы = 0 (не просрочено)
- **Итого: ~4187 баллов → critical priority**

---

### Пример 2: Средняя сделка, застряла
```sql
INSERT INTO leads (
  company, lpr, amount, status, responsible_id,
  next_step, next_date,
  paid_amount,
  lpr_established, assortment_agreed, price_agreed,
  kp_sent,
  abcd_classification, source,
  postpone_count, days_in_current_status,
  deal_created_date, close_probability,
  score, priority,
  created_at, updated_at
)
VALUES (
  'ООО Ромашка', 'Иванов И.И.', 450000, 'КП отправлено', 2,
  'Перезвонить и согласовать цену', '2025-03-20', -- просрочено!
  0,
  TRUE, TRUE, FALSE,
  TRUE,
  'B', 'Холодный обзвон',
  2, 12, -- 2 переноса, 12 дней в статусе
  '2025-03-01', 20,
  35, 'medium',
  NOW(), NOW()
);
```

**Проблемы:**
- Просрочка на 2 дня → штраф 2 × 2 = 4 балла
- Застрял в статусе 12 дней (>10) → штраф 10 баллов
- 2 переноса (скоро эскалация на 3)
- **Попадет в "Требует внимания РОПа"**

---

### Пример 3: Мелкая сделка, но быстро закрывается
```sql
INSERT INTO leads (
  company, lpr, amount, status, responsible_id,
  next_step, next_date,
  paid_amount, actual_payment_date,
  lpr_established, price_agreed, contract_signed, invoice_issued,
  kp_sent, contract_signed_doc, license_shipped,
  abcd_classification, source,
  deal_created_date, deal_closed_date, deal_cycle_days,
  close_probability,
  score, priority,
  created_at, updated_at
)
VALUES (
  'Фармперспектива', 'Вилена', 29040, 'Счет оплачен', 3,
  'Получить подтверждение оплаты', '2025-03-24',
  29040, '2025-03-22',
  TRUE, TRUE, TRUE, TRUE,
  TRUE, TRUE, TRUE,
  'C', 'Рекомендация',
  '2025-03-10', '2025-03-22', 12,
  100,
  85, 'high',
  NOW(), NOW()
);
```

**Расчет:**
- Статус "Счет оплачен" = 30
- Апрувы: 5 + 12 + 20 + 10 = 47
- Планирование: 15 + 8 = 23
- Базовые = 100
- Множитель масштаба = 1 + (29040 / 100000) × 0.1 = 1.029
- ABCD (C) = 1.0
- С множителями = 100 × 1.029 × 1.0 = 103
- Бонус за деньги = (29040 / 29040) × 30 = 30 (полная оплата)
- **Итого: 103 + 30 = 133 → critical priority**
- **Deal cycle: 12 дней (отличный результат!)**

---

### Пример 4: Провал с причиной
```sql
INSERT INTO leads (
  company, lpr, amount, status, responsible_id,
  lpr_established, assortment_agreed, price_agreed,
  kp_sent,
  failure_reason, competitors,
  abcd_classification, source,
  deal_created_date, deal_closed_date, deal_cycle_days,
  close_probability,
  score, priority,
  created_at, updated_at
)
VALUES (
  'ООО Конкурент-тест', 'Петров П.П.', 780000, 'Провал', 2,
  TRUE, TRUE, FALSE,
  TRUE,
  'Цена высокая', 'Позитив Технолоджиз, Авест',
  'B', 'Тендер',
  '2025-02-20', '2025-03-18', 26,
  0,
  0, 'low',
  NOW(), NOW()
);
```

**Аналитика:**
- Причина провала: "Цена высокая"
- Конкуренты: Позитив Технолоджиз, Авест
- Застрял на этапе "согласование цены"
- **РОП видит:** "Часто проигрываем Позитив Технолоджиз по цене"

---

### Пример 5: Повторная продажа
```sql
-- Первоначальная сделка (ID = 10)
INSERT INTO leads (
  company, lpr, amount, status, responsible_id,
  paid_amount, actual_payment_date,
  abcd_classification, source,
  deal_created_date, deal_closed_date,
  is_repeat_sale, original_lead_id,
  created_at, updated_at
)
VALUES (
  'Зеробит (серверы)', 'Александр Козлов', 8500000, 'Отгружено', 1,
  8500000, '2024-12-15',
  'A', 'Входящий',
  '2024-11-01', '2024-12-20',
  FALSE, NULL,
  '2024-11-01', '2024-12-20'
);

-- Повторная продажа (новая)
INSERT INTO leads (
  company, lpr, amount, status, responsible_id,
  next_step, next_date,
  lpr_established, assortment_agreed, price_agreed,
  abcd_classification, source,
  deal_created_date,
  is_repeat_sale, original_lead_id,
  close_probability,
  created_at, updated_at
)
VALUES (
  'Зеробит (серверы)', 'Александр Козлов', 12000000, 'Согласие на КП', 1,
  'Отправить договор', '2025-03-26',
  TRUE, TRUE, TRUE,
  'A', 'Повторный клиент',
  '2025-03-15',
  TRUE, 10, -- ссылка на первоначальную сделку
  40,
  NOW(), NOW()
);
```

**Анализ:**
- Клиент уже покупал на 8.5М
- Сейчас покупает на 12М (рост!)
- Средний чек клиента = (8.5М + 12М) / 2 = 10.25М
- **Lifecycle value = 20.5М**

---

## 3. LEAD_HISTORIES (примеры логов)

```sql
-- Смена статуса
INSERT INTO lead_histories (
  lead_id, user_id, event_type, field_name, old_value, new_value,
  ip_address, created_at, updated_at
)
VALUES 
(1, 1, 'status_changed', 'status', 'Договор отправлен', 'Договор подписан', '192.168.1.10', NOW(), NOW());

-- Перенос даты
INSERT INTO lead_histories (
  lead_id, user_id, event_type, field_name, old_value, new_value,
  comment, ip_address, created_at, updated_at
)
VALUES 
(2, 2, 'postponed', 'next_date', '2025-03-18', '2025-03-20', 'Клиент болел', '192.168.1.11', NOW(), NOW());

-- Комментарий РОПа
INSERT INTO lead_histories (
  lead_id, user_id, event_type, comment, ip_address, created_at, updated_at
)
VALUES 
(2, 1, 'commented', NULL, NULL, NULL, 'Тимур, проверь цену у конкурентов!', '192.168.1.10', NOW(), NOW());
```

---

## 4. POSTPONE_HISTORIES (история переносов)

```sql
INSERT INTO postpone_histories (
  lead_id, user_id, old_date, new_date, reason, postpone_number,
  created_at, updated_at
)
VALUES 
-- Перенос 1
(2, 2, '2025-03-15', '2025-03-18', 'Клиент на больничном', 1, '2025-03-14', '2025-03-14'),
-- Перенос 2
(2, 2, '2025-03-18', '2025-03-20', 'Бюджет не утвержден', 2, '2025-03-17', '2025-03-17'),
-- Перенос 3 (эскалация!)
(2, 2, '2025-03-20', '2025-03-22', 'ЛПР в отпуске', 3, '2025-03-19', '2025-03-19');
```

**Триггер:** после 3-го переноса → автоматическое уведомление РОПу

---

## 5. TASKS (задачи от РОПа)

```sql
INSERT INTO tasks (
  lead_id, assigned_to_id, created_by_id,
  title, description, deadline, status, priority,
  created_at, updated_at
)
VALUES 
(2, 2, 1, 
 'Разобраться с ценой у Ромашки',
 'Проверить цены у конкурентов и предложить скидку до 15%',
 '2025-03-24', 'open', 3,
 NOW(), NOW());
```

**Уведомление МОПу:**
```sql
INSERT INTO notifications (
  user_id, task_id, notification_type, title, message, priority,
  read, created_at, updated_at
)
VALUES 
(2, 1, 'task_assigned', 'Новая задача от РОПа', 
 'Разобраться с ценой у Ромашки. Дедлайн: 24.03.2025', 'high',
 FALSE, NOW(), NOW());
```

---

## 6. COMMUNICATION_LOGS (timeline)

```sql
INSERT INTO communication_logs (
  lead_id, user_id, communication_type, content, occurred_at, duration_minutes,
  created_at, updated_at
)
VALUES 
-- Звонок
(1, 1, 'call', 'Обсудили условия договора. Клиент согласен подписать в понедельник.', 
 '2025-03-20 14:30:00', 25, NOW(), NOW()),

-- Встреча
(1, 1, 'meeting', 'Презентация решения. ЛПР впечатлен функционалом AD360.',
 '2025-03-18 11:00:00', 90, NOW(), NOW()),

-- Email
(2, 2, 'email', 'Отправил КП с коммерческим предложением',
 '2025-03-15 09:45:00', NULL, NOW(), NOW()),

-- Комментарий
(2, 1, 'comment', 'Согласовал с директором скидку 10%',
 '2025-03-21 16:20:00', NULL, NOW(), NOW());
```

---

## 7. NOTIFICATIONS (примеры уведомлений)

```sql
-- Эскалация (РОПу)
INSERT INTO notifications (
  user_id, lead_id, notification_type, title, message, priority,
  metadata, read, created_at, updated_at
)
VALUES 
(1, 2, 'escalation', 'Эскалация: ООО Ромашка',
 'Лид требует внимания. Причина: 3 переноса даты', 'high',
 '{"reason": "3 переноса даты", "responsible": "Алтэя", "postpone_count": 3}',
 FALSE, NOW(), NOW());

-- Просрочка (МОПу)
INSERT INTO notifications (
  user_id, lead_id, notification_type, title, message, priority,
  read, created_at, updated_at
)
VALUES 
(2, 2, 'overdue', 'Просрочка: ООО Ромашка',
 'След. шаг просрочен на 2 дня', 'medium',
 FALSE, NOW(), NOW());

-- Низкая активность (РОПу)
INSERT INTO notifications (
  user_id, notification_type, title, message, priority,
  metadata, read, created_at, updated_at
)
VALUES 
(1, 'low_activity', 'Низкая активность: Тимур',
 'Изменений в день: 1.2 (норма: >3). Доля лидов без шага: 45%', 'medium',
 '{"user_id": 3, "changes_per_day": 1.2, "no_next_step_pct": 45}',
 FALSE, NOW(), NOW());
```

---

## 8. SETTINGS (настройки по умолчанию)

```sql
INSERT INTO settings (weights, sla_rules, close_probabilities, created_at, updated_at)
VALUES (
  '{"status_paid": 30, "lpr": 5, "price": 12, "scale_coef": 0.1, "avg_check": 100000}',
  '{"max_days_in_status": 10, "max_postpones_before_escalation": 3}',
  '{"Новый лид": 10, "КП отправлено": 20, "Договор подписан": 70, "Счет оплачен": 100}',
  NOW(), NOW()
);
```

---

## Типичные запросы для дашборда

### Топ-3 лида по баллам (МОП)
```sql
SELECT company, lpr, amount, score, priority
FROM leads
WHERE responsible_id = 2 AND status NOT IN ('Отгружено', 'Провал')
ORDER BY score DESC
LIMIT 3;
```

### Лиды в зоне риска (РОП)
```sql
SELECT company, responsible_id, score, next_date, days_in_current_status
FROM leads
WHERE (score < 30 OR next_date < CURRENT_DATE - INTERVAL '7 days')
  AND status NOT IN ('Отгружено', 'Провал')
ORDER BY score ASC
LIMIT 10;
```

### Прогноз выручки на месяц
```sql
SELECT 
  SUM(amount) as optimistic,
  SUM(amount * close_probability / 100.0) as realistic
FROM leads
WHERE expected_payment_date BETWEEN '2025-04-01' AND '2025-04-30'
  AND status NOT IN ('Провал');
```

### Топ причин провала
```sql
SELECT failure_reason, COUNT(*) as count
FROM leads
WHERE status = 'Провал' AND failure_reason IS NOT NULL
GROUP BY failure_reason
ORDER BY count DESC
LIMIT 5;
```

### Метрики МОПа
```sql
SELECT 
  COUNT(*) FILTER (WHERE status NOT IN ('Отгружено', 'Провал')) as active_leads,
  AVG(score) as avg_score,
  COUNT(*) FILTER (WHERE next_date < CURRENT_DATE) * 100.0 / COUNT(*) as overdue_pct,
  SUM(amount) FILTER (WHERE score < 30 OR next_date < CURRENT_DATE - INTERVAL '7 days') as risk_zone_value
FROM leads
WHERE responsible_id = 2;
```
