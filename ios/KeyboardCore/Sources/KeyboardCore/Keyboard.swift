import Foundation

public enum Edit: Equatable, Sendable {
    case insert(String)
    case deleteBackward
}

/// Times and deadlines are milliseconds on the same monotonic clock.
/// Only the host owns the document text and selection.
public struct Keyboard {
    public private(set) var page = Page.letters
    public private(set) var shift = Shift.once
    public private(set) var document: UUID?
    public private(set) var nextDeadline: Int?
    private var lastShift: Int?
    private var pressed: Key?
    private var held = false

    public init() {}

    public mutating func focus(document: UUID, before: String?) {
        if self.document != document {
            self = Keyboard()
            self.document = document
        }
        updateContext(before: before)
    }

    public mutating func updateContext(before: String?) {
        lastShift = nil
        guard shift != .locked else { return }
        let last = before?.last { !$0.isWhitespace || $0.isNewline }
        shift = last.map { $0.isNewline || ".!?".contains($0) ? .once : .off } ?? .once
    }

    public func label(for key: Key) -> String {
        switch key {
        case .text(" "): return "Авар мацӀ"
        case .text("Ӏ"): return "Ӏ"
        case .text(let text):
            guard page == .letters else { return text }
            let showYo = key == .text("е") && pressed == key && held
            return shift.apply(to: showYo ? "ё" : text)
        case .shift: return shift == .locked ? "Снять фиксацию регистра" : "Shift"
        case .delete: return "Удалить"
        case .enter: return "Новая строка"
        case .page(.letters): return "АБВ"
        case .page(.numbers): return "123"
        case .page(.symbols): return "#+="
        case .page(.emoji): return "Эмодзи"
        case .globe: return "Сменить клавиатуру"
        case .microphone: return "Микрофон"
        }
    }

    public mutating func press(_ key: Key, at time: Int) {
        cancelPress()
        pressed = key
        if key == .delete || key == .text("е") {
            nextDeadline = time + 420
        }
    }

    public mutating func cancelPress() {
        pressed = nil
        nextDeadline = nil
        held = false
    }

    public mutating func tick(at time: Int) -> Edit? {
        guard let deadline = nextDeadline, time >= deadline else { return nil }
        held = true
        // Never catch up with a burst of deletions after a delayed timer.
        nextDeadline = pressed == .delete ? time + 85 : nil
        return pressed == .delete ? .deleteBackward : nil
    }

    public mutating func release(at time: Int) -> Edit? {
        guard let key = pressed else { return nil }
        defer { cancelPress() }
        switch key {
        case .shift:
            if shift == .locked {
                shift = .off
                lastShift = nil
            } else if let lastShift, time - lastShift < 380 {
                shift = .locked
                self.lastShift = nil
            } else {
                shift = shift == .off ? .once : .off
                lastShift = time
            }
        case .page(let destination):
            page = destination
            lastShift = nil
        case .delete:
            return held ? nil : .deleteBackward
        case .text(" "):
            return .insert(" ")
        case .text:
            // Release can win the race with the hold timer at 420 ms.
            _ = tick(at: time)
            return .insert(label(for: key))
        case .enter, .microphone, .globe:
            break
        }
        return nil
    }
}
