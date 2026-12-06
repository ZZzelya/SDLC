# Описание дизайна программного обеспечения

**Для веб-приложения Medora**  
**Версия:** 0.4 (статическая структура ЛР6)  
**Подготовил:** Зелень А. И.  
**Дата:** 2026-12-06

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

## 6. Статическая модель структуры (ЛР6)

| Диаграмма | Файл | Назначение | Трассировка |
|---|---|---|---|
| Class | `uml/Medora_Class.png` (`uml/01_class.puml`) | Сущности MVP и связи владения | REQ-FUNC-001…009 |
| Component | `uml/Medora_Component.png` (`uml/02_component.puml`) | React SPA, Spring Boot, PostgreSQL, PDF | ADR-001, ADR-003 |
| Deployment | `uml/Medora_Deployment.png` (`uml/03_deployment.puml`) | Узлы клиента, API и БД | ADR-001 |

Связь с ЛР5: перечисление `DoseStatus` соответствует state-диаграмме; отметка приёма на sequence детализирует операции `DoseInstance`.

## 7. Связанные решения

- ADR-001 — Spring Boot + PostgreSQL  
- ADR-002 — Web Push вне MVP  
- ADR-003 — junior для PDF без сдвига дедлайна  
- ADR-004 — моделирование поведения UML (ЛР5)  
- ADR-005 — моделирование статической структуры UML (ЛР6)  
 