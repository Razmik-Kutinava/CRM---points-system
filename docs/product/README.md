# Продуктовая документация

Здесь хранятся **продуктовые** артефакты CRM «Софт Альянс» (балльная система управления продажами): PRD, архитектура, примеры данных и т.д.

**Краткий обзор проекта, стек, установка и API:** см. корневой [README.md](../../README.md).

**Согласованность документов и кода:** [DOCUMENTATION-CONSISTENCY-ANALYSIS.md](./DOCUMENTATION-CONSISTENCY-ANALYSIS.md) — иерархия источников, противоречия, что нужно для реализации.

## Содержимое

| Документ | Описание |
|----------|----------|
| [CRM-soft-alliance-mvp-v1-scope.md](./CRM-soft-alliance-mvp-v1-scope.md) | **Границы MVP v1.0:** что входит / что исключено, стек, критерии готовности (приоритет над PRD при конфликте скоупа) |
| [SCORING_SPEC.md](./SCORING_SPEC.md) | **Спецификация баллов:** формула `score`, веса, приоритеты, примеры и тестовые сценарии (источник правды для `ScoreCalculator`) |
| [PERMISSIONS_MATRIX.md](./PERMISSIONS_MATRIX.md) | **Матрица прав:** МОП/РОП, Pundit-политики, UI, ошибки, тестовые сценарии |
| [SCREENS_SPEC.md](./SCREENS_SPEC.md) | **Экраны MVP:** URL, блоки дашбордов, поля, валидации, обязательность по статусам |
| [LEAD_LIFECYCLE.md](./LEAD_LIFECYCLE.md) | **Жизненный цикл лида:** статусы, допустимые переходы, валидации, пример AASM |
| [DOCUMENTATION-CONSISTENCY-ANALYSIS.md](./DOCUMENTATION-CONSISTENCY-ANALYSIS.md) | **Анализ согласованности:** конфликты док↔док, док↔код, иерархия правды, чеклист решений |
| [PRD-crm-soft-alliance-points-v1.md](./PRD-crm-soft-alliance-points-v1.md) | Product Requirements Document v1.0 (полный текст, 22.03.2025) |
| [CRM-soft-alliance-architecture-and-status.md](./CRM-soft-alliance-architecture-and-status.md) | Архитектура backend и статус работ |
| [CRM-soft-alliance-quick-start.md](./CRM-soft-alliance-quick-start.md) | Quick Start (файлы проекта, команды) |
| [CRM-soft-alliance-data-examples.md](./CRM-soft-alliance-data-examples.md) | Примеры SQL и данных |
| [CRM-soft-alliance-database-structure.md](./CRM-soft-alliance-database-structure.md) | Структура БД и связи |
| [ADR.md](./ADR.md) | **ADR:** решения для кода (статусы, weights, PaperTrail, эскалации, seeds) |
| [DEVELOPMENT-READINESS.md](./DEVELOPMENT-READINESS.md) | **Готовность к разработке:** что уже есть, что сделать до кода, риски |

## Связанные разделы

- [Технологический стек](../stack/README.md) — ориентир по Rails и инфраструктуре
- [Роли и workflow команды](../team/README.md) — процесс от идеи до продакшена
- [Troubleshooter / отчёты о тестах](../troubleshooter/README.md) — прогоны бэкенда, инциденты, не хранить дубликаты в корне репозитория
- [Дизайн-система](../design/DESIGN_SYSTEM.md) — цвета, типографика, компоненты UI (Tailwind)
