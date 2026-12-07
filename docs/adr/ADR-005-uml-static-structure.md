---
status: accepted
date: 2026-12-06
decision-makers: Команда Medora (Зелень А. И.)
consulted: Заказчик (материалы ЛР4–ЛР5)
---

# ADR-005. Моделирование статической структуры UML

## Контекст

После построения динамической модели (ЛР5) необходимо зафиксировать статическую структуру Medora: классы по слоям приложения, программные компоненты и физическое развёртывание.

## Решение

1. **Диаграмма классов** строится по слоям Controllers → Services → Repositories/Clients → Domain. Controllers: PdfReportController, DoseController, AuthController. Services: PdfReportService, DoseService, AuthService. Доступ к данным через интерфейсы репозиториев и PdfGeneratorClient (LocalPdfGeneratorClient). Domain: User, Medication, Schedule, DoseInstance, Notification, PdfReport, DoseStatus.
2. **Диаграмма компонентов** разделяет Client (React SPA), ApplicationServer и DataStorage.
3. **Диаграмма развёртывания** размещает SPA на Client Device, API на Application Host, данные на Database Host; HTTPS и JDBC / TCP 5432.

Артефакты: `uml/01_class.puml`, `uml/02_component.puml`, `uml/03_deployment.puml`, PNG в `uml/`.

## Последствия

+ Есть полная статическая модель, согласованная с динамикой ЛР5 и стеком ADR-001.
+ Упрощается реализация слоёв Controller / Service / Repository.
− При изменении границ MVP диаграммы нужно синхронизировать с SRS/SDD.
