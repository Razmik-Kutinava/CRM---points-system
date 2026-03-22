# ScoreCalculator — техническое описание (псевдокод)

**Источник формулы:** [SCORING_SPEC.md](../product/SCORING_SPEC.md)  
**Решения по данным:** [ADR.md](../product/ADR.md) (ADR-002, ADR-003)

---

## Назначение

Класс `ScoreCalculator` получает `lead` и актуальные веса из `Setting.instance.weights` (**вложенный** JSONB: `status_weights`, `approval_weights`, `planning_weights`, `scale`, `abcd`, `penalties`, …), возвращает **целое** неотрицательное значение `score`. Затем выставляется `priority` по порогам: critical ≥130, high 70–129, medium 30–69, low <30.

---

## Псевдокод

```
def calculate(lead)
  w = Setting.instance.weights.deep_stringify_keys
  return 0 if lead.status == "Провал"

  base = status_points(lead, w)   # w["status_weights"][aasm_key]
       + approvals_sum(lead, w)   # w["approval_weights"]
       + planning_sum(lead, w)    # w["planning_weights"]

  scale = scale_multiplier(lead.amount, w["scale"])
  abcd  = abcd_multiplier(lead.abcd_classification, w["abcd"])
  comp  = competitors_multiplier(lead.competitors, w)

  core = base * scale * abcd * comp

  money = money_bonus(lead.paid_amount, lead.amount, w)

  overdue = overdue_penalty(lead.next_date, w)
  stuck   = stuck_penalty(lead, w)

  raw = core + money - overdue - stuck
  [raw.round, 0].max
end
```

### Вспомогательные функции (логика из SCORING)

- `status_points` — маппинг русского `status` на ключ AASM (`paid`, …), затем `w["status_weights"][key]`.
- `approvals_sum` — сумма весов по включённым boolean полям лида; ключи в `w["approval_weights"]` (`lpr_established`, …).
- `planning_sum` — если `next_step.present?` / `next_date.present?` (`w["planning_weights"]`).
- `scale_multiplier` — `1 + (amount / avg_check) * scale_coef` при `amount.present? && amount > 0`, иначе `1.0` (`w["scale"]`).
- `abcd_multiplier` — по букве A/B/C/D (`w["abcd"]`).
- `competitors_multiplier` — `competitor_multiplier` из `w`, если текст конкурентов present, иначе `1.0`.
- `money_bonus` — доля оплаты × `money_bonus_percent` из `w`.
- `overdue_penalty` — дни после `next_date` × `w["penalties"]["per_day"]`, если дата в прошлом.
- `stuck_penalty` — если дни в статусе > порога из `sla_rules`, штраф `w["penalties"]["stuck_status"]`.

---

## Интеграция в Rails

1. `app/services/score_calculator.rb` — класс с `.calculate(lead)`.
2. `Lead` — `after_save :recalculate_score` (с защитой от рекурсии: `update_columns` для `score`/`priority` без повторного полного каскада, либо `Lead.skip_callback` pattern).
3. `priority` обновлять тем же колбэком после расчёта `score`.

---

## Тесты (минимум)

- Сценарии из раздела 9 SCORING_SPEC.
- Границы: `amount` nil, `paid_amount` > `amount`, статус «Провал» → 0.

---

## Ключи в `weights` (пример, не исчерпывающе)

Должны совпадать с миграцией `RestructureSettingsWeightsToNested` и кодом `ScoreCalculator`; расширять только через миграцию/сид.

Вложенные объекты: `status_weights`, `approval_weights`, `planning_weights`, `scale`, `abcd`, `penalties`, плюс `money_bonus_percent`, `competitor_multiplier`.
