# История изменений требований

## 28.12.2026

В [реестр диктовки](01-диктовка.md) перенесены решения из [исходного плана](../../backlog/processed/whatsapp_telegram_voice_input_api.md).

- REQ-KBD-001 и REQ-KBD-002 — приняты аварская раскладка, ручная правка и отправка пользователем. Связаны с [первым прототипом](../../backlog/implementation/TASK-001-ios-avar-keyboard.md) и [вставкой текста](../../backlog/risky/TASK-002-ios-russian-dictation.md).
- REQ-ASR-001 — принята русская речь для [проверки iPhone](../../backlog/tasks-ready/TASK-003-ios-messenger-check.md) и [последующей проверки Android](../../backlog/tasks-ready/TASK-006-android-messenger-check.md).
- REQ-ASR-002 — принят целевой аварский язык. Отдельно запланирована [оценка моделей](../../backlog/tasks-ready/TASK-008-avar-model-comparison.md).
- REQ-ASR-003 — [обработка на сервере](../../backlog/needs-clarification/TASK-009-avar-recognition-module.md) остаётся предложением.
- REQ-IOS-001 — по решению пользователя целевая версия для первого выпуска на iPhone — **iOS 27**. Обновлены [прототип](../../backlog/implementation/TASK-001-ios-avar-keyboard.md), [запись](../../backlog/risky/TASK-002-ios-russian-dictation.md), [подключение модели](../../backlog/needs-clarification/TASK-009-avar-recognition-module.md) и проверки [русской](../../backlog/tasks-ready/TASK-003-ios-messenger-check.md) и [аварской](../../backlog/tasks-ready/TASK-010-ios-avar-dictation-check.md) диктовки.

Реализация требований ещё не начата.

### Уточнение версии iOS для TASK-001

По решению пользователя в REQ-IOS-001 зафиксирована **iOS 27.3** для
[прототипа ручного ввода](../../backlog/implementation/TASK-001-ios-avar-keyboard.md).
Обновлены критерии приёмки и [план проверки](../../backlog/implementation-plans/TASK-001-ios-avar-keyboard.plan.md).
Минимальная поддерживаемая версия продукта не установлена.

### Ручной ввод в TASK-001

- REQ-IOS-001 — пользователь указал проверять [TASK-001](../../backlog/implementation/TASK-001-ios-avar-keyboard.md) только на симуляторе iPhone. Целевая версия 27.3 сохранена. Приложение и расширение собраны с SDK 27.3.
- REQ-KBD-001 — ручной ввод реализован в расширении и проверен в поле приложения. До подтверждения в WhatsApp и Telegram и реализации на Android требование выполнено частично. Ограничения REQ-KBD-002 сохранены.

## 30.12.2026

По решению пользователя [TASK-001](../../backlog/done/2026-12-29/TASK-001-ios-avar-keyboard.md#completion) закрыта. [План](../../backlog/done/2026-12-29/TASK-001-ios-avar-keyboard.plan.md) и результаты перенесены в архив за 29.12.2026. Для REQ-IOS-001 и REQ-KBD-001 подтверждён ручной ввод в поле приложения на симуляторах iOS 27.3. Оба требования остаются частично реализованными. Проверок в WhatsApp и Telegram не было.
