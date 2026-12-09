import UIKit

final class KeyboardViewController: UIInputViewController {

    private enum LayoutMode: String, CaseIterable {
        case kurdish = "کوردی"
        case english = "EN"
        case arabic = "عربی"
        case persian = "فارسی"
    }

    private var currentMode: LayoutMode = .kurdish
    private var isNumbers = false

    private let rootStack = UIStackView()
    private let topBarStack = UIStackView()
    private let keysContainerStack = UIStackView()

    private let kurdishRows: [[String]] = [
        ["ق", "و", "ە", "ر", "ت", "ی", "ئ", "ۆ", "پ"],
        ["ا", "س", "د", "ف", "گ", "ه", "ژ", "ک", "ل"],
        ["ز", "خ", "ج", "چ", "ب", "ن", "م", "ڵ", "ڕ"]
    ]

    private let englishRows: [[String]] = [
        ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
        ["a", "s", "d", "f", "g", "h", "j", "k", "l"],
        ["z", "x", "c", "v", "b", "n", "m"]
    ]

    private let arabicRows: [[String]] = [
        ["ض", "ص", "ث", "ق", "ف", "غ", "ع", "ه", "خ", "ح", "ج"],
        ["ش", "س", "ي", "ب", "ل", "ا", "ت", "ن", "م", "ك", "ط"],
        ["ئ", "ء", "ؤ", "ر", "لا", "ى", "ة", "و", "ز", "ظ", "د"]
    ]

    private let persianRows: [[String]] = [
        ["ض", "ص", "ث", "ق", "ف", "غ", "ع", "ه", "خ", "ح", "ج", "چ"],
        ["ش", "س", "ی", "ب", "ل", "ا", "ت", "ن", "م", "ک", "گ"],
        ["ظ", "ط", "ز", "ر", "ذ", "د", "پ", "و", "ژ", "ک"]
    ]

    private let numberRows: [[String]] = [
        ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
        ["-", "/", ":", ";", "(", ")", "$", "&", "@", "\""],
        [".", ",", "?", "!", "'", "؛", "؟", "،", "+"]
    ]

    private let bgColor = UIColor(red: 0.10, green: 0.08, blue: 0.16, alpha: 1.0)
    private let keyColor = UIColor(red: 0.22, green: 0.19, blue: 0.32, alpha: 1.0)
    private let specialKeyColor = UIColor(red: 0.16, green: 0.14, blue: 0.25, alpha: 1.0)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = bgColor
        setupLayout()
        rebuildKeyboard()
    }

    private func setupLayout() {
        rootStack.axis = .vertical
        rootStack.spacing = 6
        rootStack.translatesAutoresizingMaskIntoConstraints = false

        topBarStack.axis = .horizontal
        topBarStack.spacing = 6
        topBarStack.distribution = .fillEqually
        topBarStack.translatesAutoresizingMaskIntoConstraints = false
        topBarStack.heightAnchor.constraint(equalToConstant: 32).isActive = true

        keysContainerStack.axis = .vertical
        keysContainerStack.spacing = 6
        keysContainerStack.distribution = .fillEqually
        keysContainerStack.translatesAutoresizingMaskIntoConstraints = false

        for mode in LayoutMode.allCases {
            let btn = UIButton(type: .system)
            btn.setTitle(mode.rawValue, for: .normal)
            btn.setTitleColor(.white, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
            btn.backgroundColor = specialKeyColor
            btn.layer.cornerRadius = 6
            btn.addTarget(self, action: #selector(selectLayout(_:)), for: .touchUpInside)
            topBarStack.addArrangedSubview(btn)
        }

        rootStack.addArrangedSubview(topBarStack)
        rootStack.addArrangedSubview(keysContainerStack)

        view.addSubview(rootStack)

        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            rootStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6),
            rootStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            rootStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            keysContainerStack.heightAnchor.constraint(greaterThanOrEqualToConstant: 185)
        ])
    }

    @objc private func selectLayout(_ sender: UIButton) {
        guard let title = sender.currentTitle,
              let mode = LayoutMode.allCases.first(where: { $0.rawValue == title }) else { return }
        currentMode = mode
        isNumbers = false
        rebuildKeyboard()
    }

    @objc private func toggleNumbers() {
        isNumbers.toggle()
        rebuildKeyboard()
    }

    private func currentRows() -> [[String]] {
        if isNumbers {
            return numberRows
        }
        switch currentMode {
        case .kurdish:
            return kurdishRows
        case .english:
            return englishRows
        case .arabic:
            return arabicRows
        case .persian:
            return persianRows
        }
    }

    private func rebuildKeyboard() {
        for subview in keysContainerStack.arrangedSubviews {
            keysContainerStack.removeArrangedSubview(subview)
            subview.removeFromSuperview()
        }

        for rowChars in currentRows() {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 4
            rowStack.distribution = .fillEqually

            for ch in rowChars {
                let btn = UIButton(type: .system)
                btn.setTitle(ch, for: .normal)
                btn.setTitleColor(.white, for: .normal)
                btn.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
                btn.backgroundColor = keyColor
                btn.layer.cornerRadius = 5
                btn.addTarget(self, action: #selector(insertCharacter(_:)), for: .touchUpInside)
                rowStack.addArrangedSubview(btn)
            }
            keysContainerStack.addArrangedSubview(rowStack)
        }

        keysContainerStack.addArrangedSubview(makeBottomRow())
    }

    private func makeBottomRow() -> UIStackView {
        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 5
        bottom.distribution = .fill

        let numBtn = UIButton(type: .system)
        numBtn.setTitle(isNumbers ? "ABC" : "١٢٣", for: .normal)
        numBtn.setTitleColor(.white, for: .normal)
        numBtn.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        numBtn.backgroundColor = specialKeyColor
        numBtn.layer.cornerRadius = 5
        numBtn.addTarget(self, action: #selector(toggleNumbers), for: .touchUpInside)
        numBtn.widthAnchor.constraint(equalToConstant: 46).isActive = true

        let globeBtn = UIButton(type: .system)
        globeBtn.setImage(UIImage(systemName: "globe"), for: .normal)
        globeBtn.tintColor = .white
        globeBtn.backgroundColor = specialKeyColor
        globeBtn.layer.cornerRadius = 5
        globeBtn.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        globeBtn.widthAnchor.constraint(equalToConstant: 42).isActive = true

        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle(currentMode.rawValue, for: .normal)
        spaceBtn.setTitleColor(.white, for: .normal)
        spaceBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        spaceBtn.backgroundColor = keyColor
        spaceBtn.layer.cornerRadius = 5
        spaceBtn.addTarget(self, action: #selector(insertSpace), for: .touchUpInside)

        let deleteBtn = UIButton(type: .system)
        deleteBtn.setImage(UIImage(systemName: "delete.left"), for: .normal)
        deleteBtn.tintColor = .white
        deleteBtn.backgroundColor = specialKeyColor
        deleteBtn.layer.cornerRadius = 5
        deleteBtn.addTarget(self, action: #selector(deleteBackwardKey), for: .touchUpInside)
        deleteBtn.widthAnchor.constraint(equalToConstant: 48).isActive = true

        let returnBtn = UIButton(type: .system)
        returnBtn.setImage(UIImage(systemName: "return"), for: .normal)
        returnBtn.tintColor = .white
        returnBtn.backgroundColor = UIColor(red: 0.48, green: 0.22, blue: 0.85, alpha: 1.0)
        returnBtn.layer.cornerRadius = 5
        returnBtn.addTarget(self, action: #selector(insertReturn), for: .touchUpInside)
        returnBtn.widthAnchor.constraint(equalToConstant: 52).isActive = true

        bottom.addArrangedSubview(numBtn)
        bottom.addArrangedSubview(globeBtn)
        bottom.addArrangedSubview(spaceBtn)
        bottom.addArrangedSubview(deleteBtn)
        bottom.addArrangedSubview(returnBtn)

        return bottom
    }

    @objc private func insertCharacter(_ sender: UIButton) {
        guard let text = sender.currentTitle else { return }
        textDocumentProxy.insertText(text)
    }

    @objc private func insertSpace() {
        textDocumentProxy.insertText(" ")
    }

    @objc private func deleteBackwardKey() {
        textDocumentProxy.deleteBackward()
    }

    @objc private func insertReturn() {
        textDocumentProxy.insertText("\n")
    }
}
