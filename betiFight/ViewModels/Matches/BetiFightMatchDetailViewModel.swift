import Foundation
import SwiftUI

@Observable
@MainActor
final class BetiFightMatchDetailViewModel {
    var match: BetiFightMatch?
    var stateVersion = 0

    private let favoritesStore = BetiFightFavoritesStore.shared
    private let watchedStore = BetiFightWatchedStore.shared

    init(match: BetiFightMatch) {
        self.match = match
    }

    func isFavorite(teamId: String) -> Bool {
        favoritesStore.isFavorite(kind: .team, itemId: teamId)
    }

    func toggleFavorite(teamId: String, teamName: String? = nil) {
        favoritesStore.toggleFavorite(kind: .team, itemId: teamId, displayName: teamName ?? teamId)
        BetiFightHapticManager.shared.impact(style: .light)
    }

    func isMatchFavorite() -> Bool {
        guard let match = match else { return false }
        return favoritesStore.isMatchFavorite(matchId: match.id)
    }

    func toggleMatchFavorite() {
        guard let match = match else { return }
        if favoritesStore.isMatchFavorite(matchId: match.id) {
            favoritesStore.removeMatchFavorite(matchId: match.id)
        } else {
            favoritesStore.addMatchFavorite(match)
        }
        stateVersion += 1
        BetiFightHapticManager.shared.impact(style: .light)
    }

    func isWatched() -> Bool {
        guard let match = match else { return false }
        return watchedStore.isWatched(matchId: match.id)
    }

    func toggleWatched() {
        guard let match = match else { return }
        let record = BetiFightWatchedMatchRecord(
            matchId: match.id,
            watchedAt: Date(),
            homeTeamId: match.homeTeamId,
            awayTeamId: match.awayTeamId,
            homeTeamName: match.homeTeamName,
            awayTeamName: match.awayTeamName,
            homeScore: match.homeScore,
            awayScore: match.awayScore,
            leagueName: match.leagueName
        )
        watchedStore.toggleWatched(record)
        stateVersion += 1
        BetiFightHapticManager.shared.notification(type: .success)
    }
}
