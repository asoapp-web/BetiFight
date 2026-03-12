import Foundation
import SwiftUI

@Observable
@MainActor
final class StatisticsViewModel {
    var stats = BetiFightUserStats()
    var isLoading = false

    private let statsService = BetiFightStatsService.shared
    private let watchedStore = BetiFightWatchedStore.shared

    func loadStats() {
        isLoading = true
        stats = statsService.getUserStats()
        isLoading = false
    }

    var watchedMatches: [BetiFightWatchedMatchRecord] {
        watchedStore.watchedMatches.sorted { $0.watchedAt > $1.watchedAt }
    }

    var favoriteTeams: [Favorite] {
        BetiFightFavoritesStore.shared.favorites.filter { $0.kind == .team }
    }
}
