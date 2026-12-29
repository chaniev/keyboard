import XCTest
import KeyboardCore

final class ManualInputTests: XCTestCase {
    func testGreetingAndPalochka() {
        var field = TestField()
        for letter in "привет" { field.tap(.text(String(letter))) }
        field.tap(.page(.numbers))
        field.tap(.text("!"))
        field.tap(.text(" "))
        field.tap(.page(.letters))
        XCTAssertEqual(field.text, "Привет! ")
        guard field.text == "Привет! " else { return }

        field.select(3..<3)
        field.tap(.text("Ӏ"))
        XCTAssertEqual(field.text, "ПриӀвет! ")
        XCTAssertEqual(field.text.unicodeScalars.dropFirst(3).first?.value, 0x04C0)
        field.tap(.delete)
        XCTAssertEqual(field.text, "Привет! ")
        XCTAssertEqual(field.selection, 3..<3)
    }

    func testPalochkaSurvivesShift() {
        for key in ["Ӏ", "гӀ", "кӀ", "тӀ", "хӀ", "цӀ", "чӀ"] {
            for mode in [Shift.off, .once, .locked] {
                let value = mode.apply(to: key)
                XCTAssertEqual(value.unicodeScalars.last?.value, 0x04C0)
            }
        }
        XCTAssertEqual(Shift.off.apply(to: "гӀ"), "гӀ")
        XCTAssertEqual(Shift.once.apply(to: "гӀ"), "ГӀ")
        XCTAssertEqual(Shift.locked.apply(to: "гӀ"), "ГӀ")
    }

    func testAllPairsInsertOnceInEachCase() {
        let pairs = "гъ гь гӀ къ кь кӀ лъ тӀ хъ хь хӀ цӀ чӀ".components(separatedBy: " ")
        let initial = "Гъ Гь ГӀ Къ Кь КӀ Лъ ТӀ Хъ Хь ХӀ ЦӀ ЧӀ".components(separatedBy: " ")
        let caps = "ГЪ ГЬ ГӀ КЪ КЬ КӀ ЛЪ ТӀ ХЪ ХЬ ХӀ ЦӀ ЧӀ".components(separatedBy: " ")
        XCTAssertEqual(Page.letters.rows[0], pairs.map(Key.text))
        for i in pairs.indices {
            for (taps, expected) in [(0, initial[i]), (1, pairs[i]), (2, caps[i])] {
                var field = TestField()
                for time in 0..<taps { field.tap(.shift, at: time) }
                field.tap(.text(pairs[i]), at: 100)
                XCTAssertEqual(field.edits, 1)
                XCTAssertEqual(field.text, expected)
            }
        }
    }

    func testRowsMatchMockup() {
        func keys(_ letters: String) -> [Key] { letters.map { .text(String($0)) } }
        let tail: [Key] = [.text(","), .text(" "), .text("."), .enter]
        let bottom = [Key.page(.letters), .page(.emoji)] + tail
        XCTAssertEqual(Array(Page.letters.rows.dropFirst()), [
            keys("йцукенгшщзхъ"), keys("фывапролджэӀ"),
            [.shift] + keys("ячсмитьбю") + [.delete],
            [.page(.numbers), .page(.emoji)] + tail
        ])
        XCTAssertEqual(Page.numbers.rows, [
            keys("1234567890"), keys("-/:;()₽&@\""), keys(".,?!'«»"),
            [.page(.symbols)] + keys("+*=#%_ё") + [.delete], bottom
        ])
        XCTAssertEqual(Page.symbols.rows, [
            keys("[]{}#%^*+="), keys("_\\|~<>€$£¥"), keys(".,?!…—№"),
            [.page(.numbers)] + keys("•°§±÷×ё") + [.delete], bottom
        ])
        XCTAssertEqual(Page.emoji.rows, [
            keys("😀😃😄😁😆😅😂🤣"), keys("😊🙂🙃😉😍😘😎🥳"),
            keys("🤔🫡😮😢😭😡😴🤗"), keys("👍👋👏🤝🙏❤️⛰️☀️"),
            [.page(.letters), .delete] + tail
        ])
    }

    func testSelectionAndGraphemeDeletion() {
        var field = TestField()
        field.tap(.delete)
        XCTAssertEqual(field.text, "")
        field.tap(.shift)
        field.tap(.text("чӀ"))
        field.tap(.delete)
        XCTAssertEqual(field.text, "ч")
        field.tap(.text("а"))
        field.tap(.text("т"))
        field.select(1..<2)
        field.tap(.text("ё"))
        XCTAssertEqual(field.text, "чёт")
        field.select(1..<3)
        field.tap(.delete)
        XCTAssertEqual(field.text, "ч")
        field.tap(.page(.emoji))
        field.tap(.text("❤️"))
        field.tap(.delete)
        XCTAssertEqual(field.text, "ч")
    }

    func testPagesKeepSelectionAndDraft() {
        var field = TestField()
        field.tap(.text("гъ"))
        field.select(1..<2)
        for page in [Page.numbers, .symbols, .numbers, .emoji, .letters] {
            XCTAssertTrue(field.keyboard.page.rows.joined().contains(.page(page)))
            field.tap(.page(page))
            XCTAssertEqual(field.keyboard.page, page)
            XCTAssertEqual(field.selection, 1..<2)
            XCTAssertEqual(field.text, "Гъ")
        }
        field.tap(.text("ь"))
        XCTAssertEqual(field.text, "Гь")
    }

    func testContextBeforeCursor() {
        var keyboard = Keyboard()
        for prefix in ["", "  ", "я.", "я! ", "я?  ", "я\n  ", "я\n", "я.\t"] {
            keyboard.updateContext(before: prefix)
            XCTAssertEqual(keyboard.shift, .once, prefix)
        }
        for prefix in ["пр", "пр ", "Привет, ", "я! ты"] {
            keyboard.updateContext(before: prefix)
            XCTAssertEqual(keyboard.shift, .off, prefix)
        }
    }

    func testShiftTimingAndConsumption() {
        var field = TestField()
        field.tap(.shift, at: 0)
        field.tap(.shift, at: 380)
        XCTAssertEqual(field.keyboard.shift, .once)
        field.tap(.text("гъ"), at: 385)
        field.tap(.shift, at: 390)
        XCTAssertEqual(field.keyboard.shift, .once)
        field.tap(.shift, at: 769)
        XCTAssertEqual(field.keyboard.shift, .locked)
        field.tap(.text("гъ"), at: 800)
        field.tap(.text("кь"), at: 900)
        field.tap(.shift, at: 950)
        field.tap(.text("т"), at: 990)
        XCTAssertEqual(field.text, "ГъГЪКЬт")
    }

    func testHoldingEChangesPreviewThenCommitsOnceOnRelease() {
        var field = TestField()
        field.keyboard.press(.text("е"), at: 0)
        XCTAssertNil(field.keyboard.tick(at: 419))
        XCTAssertEqual(field.keyboard.label(for: .text("е")), "Е")
        XCTAssertNil(field.keyboard.tick(at: 420))
        XCTAssertEqual(field.keyboard.label(for: .text("е")), "Ё")
        XCTAssertEqual(field.text, "")
        field.apply(field.keyboard.release(at: 430))
        XCTAssertEqual(field.keyboard.label(for: .text("е")), "е")
        field.keyboard.press(.text("е"), at: 500)
        field.apply(field.keyboard.release(at: 919))
        field.keyboard.press(.text("е"), at: 1000)
        field.apply(field.keyboard.release(at: 1420))
        XCTAssertEqual(field.text, "Ёеё")
        XCTAssertEqual(field.edits, 3)
    }

    func testDeleteHoldBoundariesAndRelease() {
        var field = TestField()
        for key in "тест" { field.tap(.text(String(key))) }
        field.keyboard.press(.delete, at: 0)
        XCTAssertNil(field.keyboard.tick(at: 419))
        field.apply(field.keyboard.tick(at: 420))
        XCTAssertEqual(field.text, "Тес")
        XCTAssertNil(field.keyboard.tick(at: 504))
        field.apply(field.keyboard.tick(at: 505))
        XCTAssertEqual(field.text, "Те")
        XCTAssertNil(field.keyboard.release(at: 520))
        XCTAssertNil(field.keyboard.tick(at: 590))
        field.tap(.delete, at: 600)
        XCTAssertEqual(field.text, "Т")
    }

    func testCancellationAndFieldChangeStopPendingInput() {
        for key in [Key.delete, .text("е"), .text("в")] {
            for changeField in [false, true] {
                var keyboard = Keyboard()
                keyboard.focus(document: UUID(), before: "текст")
                keyboard.press(key, at: 0)
                _ = keyboard.tick(at: 420)
                if changeField {
                    keyboard.focus(document: UUID(), before: "")
                } else {
                    keyboard.cancelPress()
                }
                XCTAssertNil(keyboard.tick(at: 505))
                XCTAssertNil(keyboard.release(at: 600))
                XCTAssertNil(keyboard.nextDeadline)
                keyboard.press(.text("а"), at: 700)
                XCTAssertEqual(keyboard.release(at: 710), .insert(changeField ? "А" : "а"))
            }
        }
    }

    func testUtilitiesNeverEdit() {
        var field = TestField()
        for key in [Key.microphone, .enter, .globe] { field.tap(key) }
        XCTAssertEqual(field.edits, 0)
        field.tap(.text("п"))
        XCTAssertEqual(field.text, "П")
        XCTAssertEqual(field.edits, 1)
    }
}

private struct TestField {
    var keyboard = Keyboard()
    var text = ""
    var selection = 0..<0
    var edits = 0

    mutating func select(_ range: Range<Int>) {
        selection = range
        keyboard.updateContext(before: String(text.prefix(range.lowerBound)))
    }

    mutating func tap(_ key: Key, at time: Int = 0) {
        keyboard.press(key, at: time)
        apply(keyboard.release(at: time))
    }

    mutating func apply(_ edit: Edit?) {
        guard let edit else { return }
        edits += 1
        var start = selection.lowerBound
        let replacement: String
        switch edit {
        case .insert(let value):
            replacement = value
        case .deleteBackward:
            if selection.isEmpty { start = max(0, start - 1) }
            replacement = ""
        }
        text = String(text.prefix(start)) + replacement + String(text.dropFirst(selection.upperBound))
        let cursor = start + replacement.count
        select(cursor..<cursor)
    }
}
