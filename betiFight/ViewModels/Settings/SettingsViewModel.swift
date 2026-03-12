import Foundation
import SwiftUI

@Observable
@MainActor
final class SettingsViewModel {
    var hapticEnabled: Bool {
        get {
            UserDefaults.standard.bool(forKey: BetiFightUserDefaultsKeys.bfHapticEnabled)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: BetiFightUserDefaultsKeys.bfHapticEnabled)
        }
    }

    func clearAllData() {
        BetiFightFavoritesStore.shared.clearAll()
        BetiFightWatchedStore.shared.clearAll()
        BetiFightNotesStore.shared.notes = []
        UserDefaults.standard.removeObject(forKey: BetiFightUserDefaultsKeys.bfHasCompletedOnboarding)
    }
}
