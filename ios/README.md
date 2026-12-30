# Аварская клавиатура для iPhone

В [проекте Xcode](AvarKeyboard.xcodeproj) выберите схему `AvarKeyboard`.
Приложение содержит инструкцию и пустое поле для проверки. Включите
«Аварская» через Настройки → Основные → Клавиатура → Клавиатуры →
Новая клавиатура. Удерживайте глобус в поле ввода, чтобы выбрать раскладку.
Полный доступ не требуется. Кнопка ↵ отключена, а перечёркнутый микрофон
показывает уведомление. Черновик остаётся в текущем поле.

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
Результаты для WhatsApp и Telegram фиксируются отдельно в
[карточке TASK-001](../backlog/done/2026-12-29/TASK-001-ios-avar-keyboard.md).
