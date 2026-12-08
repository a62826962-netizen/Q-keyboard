import UIKit

// Q-KEYBOARD — iOS Custom Keyboard Extension
// Add this file to a Keyboard Extension target in Xcode.
// This is the native keyboard foundation; the Godot app UI cannot be embedded
// directly inside an iOS system keyboard.

final class KeyboardViewController: UIInputViewController {

    private enum Layout: String, CaseIterable {
        case kurdish = "کوردی"
        case english = "English"
        case arabic = "العربية"
        case persian = "فارسی"
    }

    private var layout: Layout = .kurdish
    private var isShifted = false
    private var isNumbers = false
    private var isSymbols = false

    private let root = UIStackView()
    private let toolbar = UIStackView()
    private let keyArea = UIStackView()
    private let suggestionLabel = UILabel()

    private let backgroundColorValue = UIColor(red: 0.12, green: 0.13, blue: 0.15, alpha: 1)
    private let keyColor = UIColor(red: 0.23, green: 0.24, blue: 0.27, alpha: 1)
    private let specialColor = UIColor(red: 0.17, green: 0.18, blue: 0.21, alpha: 1)
    private let keyTextColor = UIColor.white

    private let englishRows = ["qwertyuiop", "asdfghjkl", "zxcvbnm"]
    private let kurdishRows = ["جحخھعغفڤقپچ", "گکمنتالبیسش", "دۆزوەڵێرڕئ"]
    private let arabicRows = ["ضصثقفغعهخحج", "شسيبلاتنمكط", "ئءؤرىةوزظ"]
    private let persianRows = ["ضصثقفغعهخحج", "شسيبلاتنمکگ", "ئءؤرىةوزظ"]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = backgroundColorValue
        buildKeyboard()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // Keep the keyboard compact enough for the iPhone keyboard area.
        preferredContentSize = CGSize(width: view.bounds.width, height: 270)
    }

    private func buildKeyboard() {
        root.axis = .vertical
        root.spacing = 8
        root.translatesAutoresizingMaskIntoConstraints = false
        root.isLayoutMarginsRelativeArrangement = true
        root.layoutMargins = UIEdgeInsets(top: 8, left: 4, bottom: 8, right: 4)
        view.addSubview(root)

        NSLayoutConstraint.activate([
            root.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            root.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            root.topAnchor.constraint(equalTo: view.topAnchor),
            root.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        buildToolbar()
        buildSuggestionRow()
        buildKeys()
    }

    private func buildToolbar() {
        toolbar.axis = .horizontal
        toolbar.distribution = .fillEqually
        toolbar.spacing = 6
        let items: [(String, Selector)] = [
            ("🌐", #selector(nextLanguage)),
            ("⇄", #selector(translateUnavailable)),
            ("⌫", #selector(deleteBackward)),
            ("⋯", #selector(showMoreInfo))
        ]

        for (title, action) in items {
            let button = makeButton(title: title, color: specialColor, fontSize: 18)
            button.addTarget(self, action: action, for: .touchUpInside)
            button.heightAnchor.constraint(equalToConstant: 34).isActive = true
            toolbar.addArrangedSubview(button)
        }
        root.addArrangedSubview(toolbar)
    }

    private func buildSuggestionRow() {
        suggestionLabel.text = "Q-KEYBOARD"
        suggestionLabel.textColor = UIColor(white: 0.78, alpha: 1)
        suggestionLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        suggestionLabel.textAlignment = .center
        suggestionLabel.heightAnchor.constraint(equalToConstant: 20).isActive = true
        root.addArrangedSubview(suggestionLabel)
    }

    private func buildKeys() {
        keyArea.axis = .vertical
        keyArea.spacing = 8
        keyArea.distribution = .fillEqually
        root.addArrangedSubview(keyArea)
        keyArea.heightAnchor.constraint(equalToConstant: 164).isActive = true
        refreshKeys()
    }

    private func refreshKeys() {
        keyArea.arrangedSubviews.forEach {
            keyArea.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let rows = currentRows()
        for (index, rowText) in rows.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually

            if index == 2 {
                let shift = makeButton(title: "⇧", color: specialColor, fontSize: 18)
                shift.addTarget(self, action: #selector(toggleShift), for: .touchUpInside)
                row.addArrangedSubview(shift)
            }

            for character in rowText {
                let value = isShifted ? String(character).uppercased() : String(character)
                let key = makeButton(title: value, color: keyColor, fontSize: 20)
                key.addTarget(self, action: #selector(insertKey(_:)), for: .touchUpInside)
                row.addArrangedSubview(key)
            }

            if index == 2 {
                let delete = makeButton(title: "⌫", color: specialColor, fontSize: 18)
                delete.addTarget(self, action: #selector(deleteBackward), for: .touchUpInside)
                row.addArrangedSubview(delete)
            }
            keyArea.addArrangedSubview(row)
        }

        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 4
        bottom.distribution = .fillProportionally

        let number = makeButton(title: isNumbers ? "ABC" : "١٢٣", color: specialColor, fontSize: 15)
        number.addTarget(self, action: #selector(toggleNumbers), for: .touchUpInside)
        bottom.addArrangedSubview(number)

        let globe = makeButton(title: "🌐", color: specialColor, fontSize: 17)
        globe.addTarget(self, action: #selector(handleGlobe), for: .touchUpInside)
        bottom.addArrangedSubview(globe)

        let spaceTitle = layout == .english ? "English" : "بۆشایی"
        let space = makeButton(title: spaceTitle, color: keyColor, fontSize: 14)
        space.addTarget(self, action: #selector(insertSpace), for: .touchUpInside)
        bottom.addArrangedSubview(space)

        let enter = makeButton(title: "↵", color: specialColor, fontSize: 18)
        enter.addTarget(self, action: #selector(insertReturn), for: .touchUpInside)
        bottom.addArrangedSubview(enter)

        keyArea.addArrangedSubview(bottom)
    }

    private func currentRows() -> [String] {
        if isNumbers {
            return isSymbols
                ? ["!@#$%^&*()", "[]{}<>+=-", ".,?/;:'\""]
                : ["1234567890", "@#$%&*-+()", ".,!?/:"]
        }
        switch layout {
        case .english: return englishRows
        case .kurdish: return kurdishRows
        case .arabic: return arabicRows
        case .persian: return persianRows
        }
    }

    private func makeButton(title: String, color: UIColor, fontSize: CGFloat) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(keyTextColor, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: fontSize, weight: .medium)
        button.backgroundColor = color
        button.layer.cornerRadius = 6
        button.layer.masksToBounds = true
        return button
    }

    @objc private func insertKey(_ sender: UIButton) {
        guard let value = sender.title(for: .normal) else { return }
        textDocumentProxy.insertText(value)
        if isShifted {
            isShifted = false
            refreshKeys()
        }
    }

    @objc private func deleteBackward() {
        textDocumentProxy.deleteBackward()
    }

    @objc private func insertSpace() {
        textDocumentProxy.insertText(" ")
    }

    @objc private func insertReturn() {
        textDocumentProxy.insertText("\n")
    }

    @objc private func toggleShift() {
        isShifted.toggle()
        refreshKeys()
    }

    @objc private func toggleNumbers() {
        isNumbers.toggle()
        isSymbols = false
        refreshKeys()
    }

    @objc private func handleGlobe() {
        advanceToNextInputMode()
    }

    @objc private func nextLanguage() {
        let all = Layout.allCases
        let next = (all.firstIndex(of: layout)! + 1) % all.count
        layout = all[next]
        isNumbers = false
        refreshKeys()
        suggestionLabel.text = "Q-KEYBOARD • \(layout.rawValue)"
    }

    @objc private func translateUnavailable() {
        // Translation needs a separate, privacy-conscious network implementation.
        // A keyboard extension cannot automatically translate arbitrary app text.
        suggestionLabel.text = "وەرگێڕان: پێویستی بە پەڕەپێدانی زیادە هەیە"
    }

    @objc private func showMoreInfo() {
        suggestionLabel.text = "Q-KEYBOARD • \(layout.rawValue)"
    }
}
