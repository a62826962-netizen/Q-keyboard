import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let vc = UIViewController()
        vc.view.backgroundColor = UIColor(red: 0.08, green: 0.06, blue: 0.13, alpha: 1.0)

        let titleLabel = UILabel()
        titleLabel.text = "Q-Keyboard"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center

        let descLabel = UILabel()
        descLabel.text = "بۆ چالاککردنی کیبۆرد:\nSettings > General > Keyboard > Keyboards > Add New Keyboard"
        descLabel.textColor = UIColor(white: 0.85, alpha: 1.0)
        descLabel.font = .systemFont(ofSize: 15, weight: .regular)
        descLabel.textAlignment = .center
        descLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, descLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        vc.view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: vc.view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: vc.view.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: vc.view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: vc.view.trailingAnchor, constant: -24)
        ])

        let win = UIWindow(frame: UIScreen.main.bounds)
        win.rootViewController = vc
        win.makeKeyAndVisible()
        self.window = win
        return true
    }
}
