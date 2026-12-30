# Журнал планирования и выполнения задач

# 2026-12-28 01:05
- moved: none
- planned_in_place: TASK-001
- skipped: none
- plans: /backlog/implementation-plans/TASK-001-ios-avar-keyboard.plan.md

# 2026-12-28 01:12
- moved: TASK-001
- planned_in_place: none
- skipped: none
- plans: /backlog/implementation-plans/TASK-001-ios-avar-keyboard.plan.md
- task: /backlog/tasks-ready/TASK-001-ios-avar-keyboard.md → /backlog/implementation/TASK-001-ios-avar-keyboard.md

# 2026-12-28 02:01 · Реализация TASK-001
- [Карточка и результаты](../implementation/TASK-001-ios-avar-keyboard.md) · [План](../implementation-plans/TASK-001-ios-avar-keyboard.plan.md) · [Прототип](../../ios/README.md)
- Ветка `feature/TASK-001-ios-avar-keyboard`. Добавлены Swift-пакет, приложение, расширение и UI-тест. В соответствии с уточнением пользователя проверки проводились на симуляторах.
- Сборки с SDK 27.3 прошли. После воспроизведения ошибки ввода прошли 12 тестов модели. Установленное расширение проверено в поле приложения на симуляторах iPhone Air и iPhone SE с iOS 26.4.1 (23E254a).
- REQ-KBD-001 и REQ-IOS-001 реализованы частично. Карточка остаётся в `implementation/`. Запуск на iOS 27.3 и сценарии WhatsApp и Telegram не подтверждены.

# 2026-12-29 19:02 · UI-тест TASK-001
- [Сценарий](../../ios/AvarKeyboardUITests/ManualInputUITests.swift) · [Результаты и снимки экрана](../implementation/TASK-001-ios-avar-keyboard.md#проверки-29122026)
- Исправлены поиск пункта Настроек и перемещение курсора в XCUITest. Добавлены проверка Shift и смена клавиатуры в обеих ориентациях. Код приложения и расширения не менялся.
- Полный сценарий прошёл в четырёх прогонах. На iOS 27.3 (24C64) проверены iPhone Air в двух темах и первая установка на iPhone 17e в светлой теме. Повторная проверка на iPhone Air с iOS 26.4.1 (23E254a) также прошла. Все 12 тестов модели прошли.
- WhatsApp и Telegram на симуляторах отсутствуют. Проверки в обоих мессенджерах остаются открытыми.

# 2026-12-30 00:25 · Завершение TASK-001
- Пользователь поручил закрыть прототип ручного ввода. Дата интеграции в `main` — 2026-12-29, PR #1, `3f2ca36`. Проверки в WhatsApp и Telegram пропущены.
- `/backlog/implementation/TASK-001-ios-avar-keyboard.md` → [карточка](../done/2026-12-29/TASK-001-ios-avar-keyboard.md)
- `/backlog/implementation-plans/TASK-001-ios-avar-keyboard.plan.md` → [план и контракт проверок](../done/2026-12-29/TASK-001-ios-avar-keyboard.plan.md)
- `/backlog/implementation-plans/TASK-001-ios-avar-keyboard/` → [9 снимков экрана](../done/2026-12-29/TASK-001-ios-avar-keyboard/)
