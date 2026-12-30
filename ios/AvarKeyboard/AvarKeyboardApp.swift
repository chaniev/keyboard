import SwiftUI

@main
struct AvarKeyboardApp: App {
    var body: some Scene {
        WindowGroup { SetupView() }
    }
}

private struct SetupView: View {
    @State private var draft = ""
    @FocusState private var testing: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("Попробуйте набрать текст", text: $draft, axis: .vertical)
                        .lineLimit(2...4)
                        .autocorrectionDisabled()
                        .focused($testing)
                        .accessibilityIdentifier("draft")
                } header: {
                    Text("Проверка ввода")
                } footer: {
                    Text("Для «ё» удерживайте «е». Синяя клавиша вводит палочку Ӏ. Если внизу есть микрофон iOS, нажмите его и скажите фразу по-русски.")
                }

                Section("Как включить") {
                    step(1, "В Настройках откройте «Основные» → «Клавиатура» → «Клавиатуры».")
                    step(2, "Нажмите «Новая клавиатура» и добавьте «Аварская». Полный доступ не нужен.")
                    step(3, "В поле ввода удерживайте глобус и выберите «Аварская».")
                }
            }
            .navigationTitle("Аварская")
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                if testing {
                    Button("Готово") { testing = false }
                }
            }
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        Label {
            Text(text).padding(.vertical, 5)
        } icon: {
            Image(systemName: "\(number).circle.fill")
                .font(.title2)
                .foregroundStyle(.blue)
        }
    }
}
