#if targetEnvironment(simulator)
import XCTest

@MainActor
final class ManualInputUITests: XCTestCase {
    private let app = XCUIApplication()

    // Keep this test on a dedicated simulator. Reinstalling an extension can
    // remove it from the enabled keyboards, so check Settings on each run.
    private func enableKeyboard() {
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        settings.launch()
        settings.buttons["com.apple.settings.general"].firstMatch.tap()
        let keyboard = settings.buttons["com.apple.settings.general.keyboard"].firstMatch
        if keyboard.exists {
            keyboard.tap()
        } else {
            settings.cells["Keyboard"].tap()
        }
        settings.cells["KEYBOARDS"].tap()
        let installed = settings.cells["org.avar.keyboard.extension"]
        if !installed.exists {
            settings.cells["AddNewKeyboard"].tap()
            settings.cells["org.avar.keyboard"].tap()
        }
        XCTAssertTrue(installed.waitForExistence(timeout: 3))
        settings.terminate()
    }

    private var globe: XCUIElement {
        let labels = ["Следующая клавиатура", "Next keyboard", "Next Keyboard", "Сменить клавиатуру"]
        return app.buttons.matching(NSPredicate(format: "label IN %@", labels)).firstMatch
    }

    private func selectAvarKeyboard() {
        let palochka = app.buttons["Палочка"]
        if palochka.waitForExistence(timeout: 1.5) { return }
        let labels = ["Continue", "Продолжить"]
        let onboarding = app.buttons.matching(NSPredicate(format: "label IN %@", labels)).firstMatch
        if onboarding.exists { onboarding.tap() }
        globe.press(forDuration: 0.7)
        if onboarding.exists {
            onboarding.tap()
            globe.press(forDuration: 0.7)
        }
        if palochka.exists { return }
        app.cells.matching(NSPredicate(format: "label CONTAINS[c] %@", "Аварская")).firstMatch.tap()
        XCTAssertTrue(palochka.waitForExistence(timeout: 3))
    }

    private func capture(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func switchAwayAndBack() {
        let palochka = app.buttons["Палочка"]
        XCTAssertTrue(palochka.wait(for: \.isHittable, toEqual: true, timeout: 3))
        globe.tap()
        XCTAssertTrue(palochka.waitForNonExistence(timeout: 3))
        selectAvarKeyboard()
        XCTAssertTrue(app.buttons["123"].wait(for: \.isHittable, toEqual: true, timeout: 3))
    }

    func testDraftInSystemKeyboard() {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        enableKeyboard()
        app.launch()
        let field = app.textFields["draft"]
        field.tap()
        selectAvarKeyboard()
        XCTAssertFalse(app.buttons["Новая строка"].isEnabled)
        XCTAssertLessThan(field.frame.maxY, app.buttons["Гъ"].frame.minY)
        for key in ["П", "р", "и", "в", "е", "т", "123", "!", "Пробел", "АБВ"] {
            app.buttons[key].tap()
        }
        XCTAssertEqual(field.value as? String, "Привет! ")
        // Use the text field's touch cursor, keeping the software keyboard active.
        let font = UIFont.preferredFont(forTextStyle: .body)
        func position(after prefix: NSString) -> XCUICoordinate {
            let size = prefix.size(withAttributes: [.font: font])
            return field.coordinate(withNormalizedOffset: .zero)
                .withOffset(CGVector(dx: size.width, dy: size.height / 2))
        }
        position(after: "Привет! ").press(forDuration: 0.6, thenDragTo: position(after: "При"))
        capture("Курсор")
        app.buttons["Палочка"].tap()
        XCTAssertEqual(field.value as? String, "ПриӀвет! ")
        capture("Палочка")
        app.buttons["Удалить"].tap()
        XCTAssertEqual(field.value as? String, "Привет! ")

        app.buttons["Микрофон"].tap()
        XCTAssertTrue(app.staticTexts["Диктовка отключена"].waitForExistence(timeout: 1.5))
        XCTAssertEqual(field.value as? String, "Привет! ")
        capture("Диктовка отключена")
        app.buttons["е"].press(forDuration: 0.6)
        XCTAssertEqual(field.value as? String, "Приёвет! ")
        app.buttons["Удалить"].tap()
        switchAwayAndBack()
        XCTAssertEqual(field.value as? String, "Привет! ")

        app.buttons["Shift"].tap()
        app.buttons["Гъ"].tap()
        app.buttons["Shift"].doubleTap()
        app.buttons["ГЪ"].tap()
        app.buttons["ГӀ"].tap()
        XCTAssertEqual(field.value as? String, "ПриГъГЪГӀвет! ")
        capture("Фиксация регистра")
        app.buttons["Снять фиксацию регистра"].tap()
        for _ in 0..<6 { app.buttons["Удалить"].tap() }
        XCTAssertEqual(field.value as? String, "Привет! ")

        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        let pairs = "гъ гь гӀ къ кь кӀ лъ тӀ хъ хь хӀ цӀ чӀ".components(separatedBy: " ")
        XCTAssertTrue(app.buttons["гъ"].waitForExistence(timeout: 3))
        capture("Сочетания")
        for key in pairs {
            let button = app.buttons[key]
            XCTAssertTrue(button.isHittable, key)
            button.tap()
        }
        let expected = "При" + pairs.joined() + "вет! "
        XCTAssertEqual(field.value as? String, expected)
        capture("Ввод сочетаний")
        switchAwayAndBack()
        XCTAssertEqual(field.value as? String, expected)
        capture("Возврат к раскладке")

        for key in ["123", "#+=", "№", "Эмодзи", "❤️", "АБВ"] {
            app.buttons[key].tap()
        }
        let inserted = "При" + pairs.joined() + "№❤️"
        XCTAssertEqual(field.value as? String, inserted + "вет! ")
        app.buttons["Удалить"].press(forDuration: 0.7)
        let result = field.value as? String ?? ""
        XCTAssertTrue(result.hasSuffix("вет! "))
        XCTAssertLessThanOrEqual(result.count, expected.count)
        app.buttons["а"].tap()
        XCTAssertEqual(field.value as? String, String(result.dropLast(5)) + "авет! ")
    }
}
#endif
