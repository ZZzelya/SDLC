---
status: accepted
date: 2026-12-06
decision-makers: Команда Medora (Зелень А. И.)
consulted: Заказчик (материалы ЛР4–ЛР5)
---

# ADR-005. Моделирование статической структуры UML

## Контекст

После построения динамической модели (ЛР5) необходимо зафиксировать статическую структуру Medora: классы предметной области, программные компоненты и физическое развёртывание. Это нужно для трассировки SRS → SDD и для реализации MVP по плану ЛР4.

## Решение

1. **Диаграмма классов** отражает сущности MVP (User, Medication, Schedule, DoseInstance, Notification, PdfReport) и перечисление DoseStatus (PLANNED, TAKEN, SKIPPED, MISSED). Связи: композиция User→Medication/Notification/PdfReport; композиция Medication→Schedule→DoseInstance; агрегация PdfReport→Medication.
2. **Диаграмма компонентов** разделяет Client (React SPA), ApplicationServer (ApiGateway и сервисы) и DataStorage (JPA, PostgreSQL, NotificationService, PdfFileStore); взаимодействие через интерфейсы RestApi, PersistData, NotifyUser, StoreFiles.
3. **Диаграмма развёртывания** размещает SPA на Client Device, API на Application Host, данные на Database Host; взаимодействие по HTTPS и JDBC / TCP 5432; артефакт поставки — medora-app.zip.

Артефакты: `uml/01_class.puml`, `uml/02_component.puml`, `uml/03_deployment.puml`, PNG в `uml/`.

## Последствия

+ Есть полная статическая модель, согласованная с динамикой ЛР5 и стеком ADR-001.  
+ Упрощается реализация слоёв Client / ApplicationServer / DataStorage.  
− При изменении границ MVP диаграммы нужно синхронизировать с SRS/SDD.
