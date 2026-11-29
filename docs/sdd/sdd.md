# Описание дизайна программного обеспечения

**Для веб-приложения Medora**  
**Версия:** 0.3 (динамическая модель ЛР5)  
**Подготовил:** Зелень А. И.  
**Дата:** 2026-11-30

## 1. Назначение

SDD фиксирует архитектуру Medora после двух раундов согласования с заказчиком.

## 2. Границы MVP

Входит: справочник лекарств, расписание, ежедневные отметки, остатки, карточка лекарства, напоминания в UI, базовая история, **экспорт PDF-отчёта (REQ-FUNC-009)**.

Не входит в MVP: полноценный Web Push и расширенные фильтры истории (REQ-FUNC-005 — post-MVP).

## 3. Компоненты

Medicine, Schedule, Intake, Stock, Notifications (UI), History, MedicineCard, **PdfReport**.

## 4. Архитектура

Клиент → Spring Boot API → PostgreSQL.  
PDF формируется на backend; junior участвует в UI/шаблоне (см. ADR-003).

## 5. Динамическая модель поведения (ЛР5)

| Диаграмма | Файл | Назначение | Трассировка |
|---|---|---|---|
| Use case | `uml/Medora_UseCase.png` (`uml/01_use_case.puml`) | Актёры и прецеденты MVP | REQ-FUNC-001…009 |
| Activity | `uml/Medora_Activity.png` (`uml/02_activity.puml`) | Отметка приёма с проверкой остатка | REQ-FUNC-003, REQ-FUNC-006 |
| State | `uml/Medora_State.png` (`uml/03_state.puml`) | Жизненный цикл DoseIntake | REQ-FUNC-002, REQ-FUNC-003, REQ-FUNC-004 |
| Sequence | `uml/Medora_Sequence.png` (`uml/04_sequence.puml`) | `POST /api/doses/{id}/take` | REQ-FUNC-003, REQ-FUNC-006 |

Глоссарий: `docs/glossary.md`.  
Доп. спецификации и потоки событий: `docs/supplementary-specs.md`.

## 6. Связанные решения

- ADR-001 — Spring Boot + PostgreSQL  
- ADR-002 — Web Push вне MVP  
- ADR-003 — junior для PDF без сдвига дедлайна  
- ADR-004 — моделирование поведения UML (ЛР5)  