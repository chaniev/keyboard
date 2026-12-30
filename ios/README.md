# Аварская клавиатура для iPhone

[Установка на свой iPhone без App Store](INSTALL.md) · iOS 27.0 или новее

В [проекте Xcode](AvarKeyboard.xcodeproj) выберите схему `AvarKeyboard`.
Приложение содержит инструкцию и пустое поле для проверки. Включите
«Аварская» через Настройки → Основные → Клавиатура → Клавиатуры →
Новая клавиатура. Удерживайте глобус в поле ввода, чтобы выбрать раскладку.
Полный доступ не требуется. Кнопка ↵ отключена. Черновик остаётся в текущем поле.

## Системная диктовка

Клавиатура оставляет iOS возможность показать системный микрофон
([hasDictationKey](https://developer.apple.com/documentation/uikit/uiinputviewcontroller/hasdictationkey)).
Само расширение не записывает звук. [Как проверить диктовку на iPhone](INSTALL.md#проверка-диктовки)

30.12.2026 владелец iPhone Air с iOS 27.3.1 проверил сборку 1.0 (2)
в поле приложения «Аварская». После диктовки появился русский текст,
аварская раскладка осталась активной. На симуляторе iPhone Air с iOS 27.3
кнопка видна в обеих ориентациях. Проверки диктовки в WhatsApp и Telegram
и распознавания аварской речи остаются открытыми.

## Проверки

Все команды выполняются из корня репозитория. Для проверки модели ввода
без симулятора достаточно `swift test --package-path ios/KeyboardCore`.

UI-тест устанавливает приложение, включает расширение через Настройки
и переключает клавиатуры. Используйте отдельный симулятор с русским или
английским интерфейсом. Для первого запуска с установленной средой iOS 27.3
выполните следующие команды.

```sh
sim=$(xcrun simctl create 'Аварская · TASK-001' \
  com.apple.CoreSimulator.SimDeviceType.iPhone-Air \
  com.apple.CoreSimulator.SimRuntime.iOS-27-3)
xcrun simctl boot "$sim"
xcrun simctl bootstatus "$sim"
xcodebuild -project ios/AvarKeyboard.xcodeproj -scheme AvarKeyboard \
  -sdk iphonesimulator27.3 -destination "platform=iOS Simulator,id=$sim" \
  -parallel-testing-enabled NO test
```

Для повторного прогона на том же симуляторе используйте последнюю команду.
Тему можно поменять через `xcrun simctl ui "$sim" appearance dark` или
`xcrun simctl ui "$sim" appearance light`. Тест прикладывает скриншоты к
отчёту Xcode. Для дополнительной проверки на среде 26.4 в первой команде
замените `iOS-27-3` на `iOS-26-4`. SDK в обоих случаях 27.3.

Тест вводит текст через установленное расширение в поле приложения.
Микрофон в тесте не нажимается.
Результаты для WhatsApp и Telegram фиксируются отдельно в
[карточке TASK-001](../backlog/done/2026-12-29/TASK-001-ios-avar-keyboard.md).
