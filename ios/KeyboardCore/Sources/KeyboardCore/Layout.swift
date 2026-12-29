public enum Key: Equatable, Sendable {
    case text(String)
    case page(Page)
    case shift, delete, enter, globe, microphone
}

public enum Page: Sendable {
    case letters, numbers, symbols, emoji

    public var rows: [[Key]] {
        func keys(_ string: String) -> [Key] {
            string.map { .text(String($0)) }
        }

        let main: [[Key]]
        switch self {
        case .letters:
            main = [
                "гъ гь гӀ къ кь кӀ лъ тӀ хъ хь хӀ цӀ чӀ".split(separator: " ").map { .text(String($0)) },
                keys("йцукенгшщзхъ"),
                keys("фывапролджэӀ"),
                [.shift] + keys("ячсмитьбю") + [.delete]
            ]
        case .numbers:
            main = [
                keys("1234567890"), keys("-/:;()₽&@\""), keys(".,?!'«»"),
                [.page(.symbols)] + keys("+*=#%_ё") + [.delete]
            ]
        case .symbols:
            main = [
                keys("[]{}#%^*+="), keys("_\\|~<>€$£¥"), keys(".,?!…—№"),
                [.page(.numbers)] + keys("•°§±÷×ё") + [.delete]
            ]
        case .emoji:
            main = [
                keys("😀😃😄😁😆😅😂🤣"), keys("😊🙂🙃😉😍😘😎🥳"),
                keys("🤔🫡😮😢😭😡😴🤗"), keys("👍👋👏🤝🙏❤️⛰️☀️")
            ]
        }

        let bottom: [Key] = [
            .page(self == .letters ? .numbers : .letters),
            self == .emoji ? .delete : .page(.emoji),
            .text(","), .text(" "), .text("."), .enter
        ]
        return main + [bottom]
    }
}

public enum Shift: Sendable {
    case off, once, locked

    public func apply(to text: String) -> String {
        switch self {
        case .off: return text
        // Lowercasing the suffix (e.g. via capitalized) changes Ӏ to U+04CF.
        case .once: return text.prefix(1).uppercased() + text.dropFirst()
        case .locked: return text.uppercased()
        }
    }
}
