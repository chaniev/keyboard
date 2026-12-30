import KeyboardCore
import UIKit

final class KeyboardViewController: UIInputViewController {
    private var keyboard = Keyboard()
    private var rows: [[KeyButton]] = []
    private var displayedPage: Page?
    private weak var activeButton: KeyButton?
    private var timer: Timer?
    private let globe = UIButton(type: .system)

    private var now: Int { Int(ProcessInfo.processInfo.systemUptime * 1_000) }

    private let keypad = UIView()
    private lazy var height = keypad.heightAnchor.constraint(equalToConstant: 304)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Palette.background
        keypad.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keypad)
        height.priority = UILayoutPriority(999)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            keypad.topAnchor.constraint(equalTo: safe.topAnchor),
            keypad.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            keypad.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            keypad.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            height
        ])

        let configuration = UIImage.SymbolConfiguration(pointSize: 22)
        globe.setImage(UIImage(systemName: "globe", withConfiguration: configuration), for: .normal)
        globe.tintColor = Palette.ink
        globe.accessibilityLabel = keyboard.label(for: .globe)
        globe.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        keypad.addSubview(globe)
        render()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Let iOS provide its own dictation key when available.
        hasDictationKey = false
        synchronize()
    }

    override func viewWillDisappear(_ animated: Bool) {
        cancelInput()
        super.viewWillDisappear(animated)
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        globe.isHidden = !needsInputModeSwitchKey
        let keyHeight: CGFloat = view.bounds.width > 550 ? 172 : 260
        height.constant = keyHeight + (globe.isHidden ? 0 : 44)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let area = keypad.bounds
        let landscape = area.width > 550

        let utilities: CGFloat = globe.isHidden ? 0 : 44
        let grid = area.insetBy(dx: landscape ? 6 : 3, dy: 2)
        let shorter: CGFloat = keyboard.page == .letters ? 4 : 0
        let rowHeight = (grid.height - utilities + shorter) / CGFloat(rows.count)
        var y = grid.minY
        for (index, row) in rows.enumerated() {
            let unit = grid.width / row.reduce(0) { $0 + $1.units }
            let h = rowHeight - (index == 0 ? shorter : 0)
            var x = grid.minX
            for button in row {
                let end = x + button.units * unit
                button.frame = CGRect(x: x.rounded(), y: y.rounded(),
                                      width: end.rounded() - x.rounded(), height: (y + h).rounded() - y.rounded())
                x = end
            }
            y += h
        }
        globe.frame = CGRect(x: grid.minX + 12, y: y, width: 44, height: utilities)
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        synchronize()
    }

    override func selectionDidChange(_ textInput: UITextInput?) {
        super.selectionDidChange(textInput)
        synchronize()
    }

    private func synchronize() {
        guard isViewLoaded else { return }
        let proxy = textDocumentProxy
        if keyboard.document != proxy.documentIdentifier {
            cancelInput()
        }
        keyboard.focus(document: proxy.documentIdentifier, before: proxy.documentContextBeforeInput)
        switch proxy.keyboardAppearance {
        case .dark: overrideUserInterfaceStyle = .dark
        case .light: overrideUserInterfaceStyle = .light
        default: overrideUserInterfaceStyle = .unspecified
        }
        render()
    }

    private func render() {
        if displayedPage != keyboard.page {
            for button in rows.joined() { button.removeFromSuperview() }
            displayedPage = keyboard.page
            rows = keyboard.page.rows.enumerated().map { index, keys in
                keys.map { key in
                    let button = KeyButton(key: key, page: keyboard.page, row: index)
                    button.addTarget(self, action: #selector(press), for: .touchDown)
                    button.addTarget(self, action: #selector(releaseKey), for: .touchUpInside)
                    button.addTarget(self, action: #selector(cancelKey), for: [.touchCancel, .touchDragExit, .touchUpOutside])
                    keypad.addSubview(button)
                    return button
                }
            }
            view.setNeedsLayout()
        }
        for button in rows.joined() { button.refresh(keyboard) }
    }

    @objc private func press(_ sender: KeyButton) {
        if keyboard.document != textDocumentProxy.documentIdentifier {
            synchronize()
            guard sender.superview != nil else { return }
        }
        cancelInput()
        activeButton = sender
        keyboard.press(sender.key, at: now)
        scheduleTimer()
    }

    @objc private func releaseKey(_ sender: KeyButton) {
        guard sender === activeButton, sameDocument() else { return }
        timer?.invalidate()
        activeButton = nil
        apply(keyboard.release(at: now))
    }

    @objc private func cancelKey(_ sender: KeyButton) {
        if sender === activeButton {
            cancelInput()
            render()
        }
    }

    private func cancelInput() {
        timer?.invalidate()
        activeButton = nil
        keyboard.cancelPress()
    }

    private func scheduleTimer() {
        guard let deadline = keyboard.nextDeadline else { return }
        let interval = Double(max(0, deadline - now)) / 1_000
        let timer = Timer(timeInterval: interval, target: self, selector: #selector(tick), userInfo: nil, repeats: false)
        self.timer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    @objc private func tick(_ sender: Timer) {
        guard sender === timer, activeButton != nil, sameDocument() else { return }
        apply(keyboard.tick(at: now))
        scheduleTimer()
    }

    // Recheck on release and every repeat, even before UIKit reports a focus change.
    private func sameDocument() -> Bool {
        if keyboard.document == textDocumentProxy.documentIdentifier { return true }
        synchronize()
        return false
    }

    private func apply(_ edit: Edit?) {
        let proxy = textDocumentProxy
        switch edit {
        case .insert(let text):
            proxy.insertText(text)
            keyboard.updateContext(before: proxy.documentContextBeforeInput ?? text)
        case .deleteBackward:
            proxy.deleteBackward()
            keyboard.updateContext(before: proxy.documentContextBeforeInput)
        case nil:
            break
        }
        render()
    }
}
