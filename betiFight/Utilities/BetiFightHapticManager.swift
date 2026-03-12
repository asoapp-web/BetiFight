import UIKit

final class BetiFightHapticManager {
    static let shared = BetiFightHapticManager()

    private var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: BetiFightUserDefaultsKeys.bfHapticEnabled)
    }

    private init() {}

    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard isEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        guard isEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }

    func selection() {
        guard isEnabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}
