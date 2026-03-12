import Foundation

final class BetiFightStatsService {
    static let shared = BetiFightStatsService()

    private let watchedStore = BetiFightWatchedStore.shared
    private let favoritesStore = BetiFightFavoritesStore.shared

    private init() {}

    func getUserStats() -> BetiFightUserStats {
        let watchedMatches = watchedStore.watchedMatches
        let favorites = favoritesStore.favorites

        var watchedByLeague: [String: Int] = [:]
        var watchedByTeam: [String: Int] = [:]

        for match in watchedMatches {
            if let leagueName = match.leagueName {
                watchedByLeague[leagueName, default: 0] += 1
            }
            watchedByTeam[match.homeTeamName, default: 0] += 1
            watchedByTeam[match.awayTeamName, default: 0] += 1
        }

        return BetiFightUserStats(
            totalWatchedMatches: watchedMatches.count,
            watchedMatchesByLeague: watchedByLeague,
            watchedMatchesByTeam: watchedByTeam,
            favoriteTeamsCount: favorites.filter { $0.kind == .team }.count,
            favoriteLeaguesCount: favorites.filter { $0.kind == .league }.count
        )
    }
}
