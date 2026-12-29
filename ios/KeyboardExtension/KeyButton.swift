import KeyboardCore
import UIKit

enum Palette {
    static let background = color(0xDBE5F1, 0x1B273B)
    static let ink = color(0x111E32, 0xF9FBFF)
    static let muted = color(0x536379, 0xC0CFE3)
    static let key = color(0xFFFFFF, 0x455368)
    static let utility = color(0xB7C6D9, 0x33425A)
    static let pair = color(0xE3F0FF, 0x2B4A73)
    static let accent = color(0x1254A8, 0xADD4FF)
    static let bright = color(0x246AD3, 0x2770D8)

    private static func color(_ light: Int, _ dark: Int) -> UIColor {
        UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        }
    }
}

/// The control fills its cell. Only the visible key cap is inset.
final class KeyButton: UIControl {
    let key: Key
    let units: CGFloat
    private let cap = UIView()
    private let caption = UILabel()
    private let symbol = UIImageView()
    private let isPair: Bool
    private let isEmoji: Bool
    private var fill = Palette.key
    private var ink = Palette.ink

    init(key: Key, page: Page, row: Int) {
        self.key = key
        isPair = page == .letters && row == 0
        isEmoji = page == .emoji && row < 4
        switch key {
        case .shift: units = 1.5
        case .delete: units = row == 4 ? 1.35 : 1.5
        case .page(.emoji): units = 1.35
        case .page: units = row == 4 ? 1.8 : 1.5
        case .text(" "): units = 5
        case .enter: units = 1.85
        default: units = 1
        }

        super.init(frame: .zero)
        isAccessibilityElement = true
        accessibilityTraits = [.button, .keyboardKey]
        cap.isUserInteractionEnabled = false
        cap.layer.shadowColor = UIColor.black.cgColor
        cap.layer.shadowOffset = CGSize(width: 0, height: 1.3)
        cap.layer.shadowRadius = 0.7
        addSubview(cap)
        caption.textAlignment = .center
        caption.adjustsFontSizeToFitWidth = true
        caption.minimumScaleFactor = 0.55
        cap.addSubview(caption)
        symbol.contentMode = .scaleAspectFit
        cap.addSubview(symbol)

        switch key {
        case .text("Ӏ"):
            fill = Palette.bright
            ink = .white
        case .text(" "):
            ink = Palette.muted
        case .text:
            if isPair {
                fill = Palette.pair
                ink = Palette.accent
            }
        case .enter:
            isEnabled = false
            accessibilityTraits.insert(.notEnabled)
            alpha = 0.45
            fill = Palette.utility
        default:
            fill = Palette.utility
        }
    }

    required init?(coder: NSCoder) { fatalError("Use init(key:page:row:)") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let compact = bounds.height < 44
        let padding: CGFloat = isPair ? 1.5 : 2
        cap.frame = bounds.insetBy(dx: padding, dy: compact ? 2.5 : 4.5)
        cap.layer.cornerRadius = min(8, cap.bounds.height * 0.17)
        caption.frame = cap.bounds.insetBy(dx: 1, dy: 0)
        let size: CGFloat
        switch key {
        case .text(" "), .page: size = 16
        case .text where isPair: size = min(17, bounds.width * 0.47)
        case .text where isEmoji: size = min(28, cap.bounds.height * 0.72)
        default: size = min(21, cap.bounds.height * 0.63)
        }
        caption.font = .systemFont(ofSize: size, weight: isPair || key == .text("Ӏ") ? .semibold : .regular)
        let iconSize = min(23, cap.bounds.height * 0.68, cap.bounds.width * 0.74)
        symbol.frame = CGRect(x: cap.bounds.midX - iconSize / 2, y: cap.bounds.midY - iconSize / 2,
                              width: iconSize, height: iconSize)
    }

    func refresh(_ keyboard: Keyboard) {
        let title = keyboard.label(for: key)
        accessibilityLabel = title
        var icon: String?
        switch key {
        case .shift:
            fill = keyboard.shift == .off ? Palette.utility : Palette.key
            icon = keyboard.shift == .locked ? "capslock.fill" : keyboard.shift == .once ? "shift.fill" : "shift"
            accessibilityValue = keyboard.shift == .off ? "Выключен" : "Включен"
        case .enter: icon = "return"
        case .delete: icon = "delete.left"
        case .page(.emoji): icon = "face.smiling"
        case .text(" "): accessibilityLabel = "Пробел"
        case .text("Ӏ"): accessibilityLabel = "Палочка"
        case .text("е"): accessibilityHint = "Удерживайте для ё"
        default: break
        }
        if let icon {
            symbol.image = UIImage(systemName: icon)
        } else {
            caption.text = title
        }
        updateHighlight()
    }

    override var isHighlighted: Bool {
        didSet { updateHighlight() }
    }

    private func updateHighlight() {
        cap.backgroundColor = isHighlighted ? Palette.bright : fill
        caption.textColor = isHighlighted ? .white : ink
        symbol.tintColor = caption.textColor
        cap.layer.shadowOpacity = isHighlighted ? 0 : 0.24
        cap.bounds.origin.y = isHighlighted ? -1 : 0
    }

    override func accessibilityActivate() -> Bool {
        guard isEnabled else { return false }
        sendActions(for: .touchDown)
        sendActions(for: .touchUpInside)
        return true
    }
}
