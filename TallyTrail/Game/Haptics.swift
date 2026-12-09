import UIKit

@MainActor
enum Haptics {
    private static let selection = UISelectionFeedbackGenerator()
    private static let notification = UINotificationFeedbackGenerator()

    static func tile() {
        selection.selectionChanged()
    }

    static func success() {
        notification.notificationOccurred(.success)
    }

    static func rejected() {
        notification.notificationOccurred(.warning)
    }
}
