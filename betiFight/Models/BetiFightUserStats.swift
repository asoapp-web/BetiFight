import Foundation

struct BetiFightUserStats: Codable, Equatable {
    var totalWatchedMatches: Int = 0
    var watchedMatchesByLeague: [String: Int] = [:]
    var watchedMatchesByTeam: [String: Int] = [:]
    var favoriteTeamsCount: Int = 0
    var favoriteLeaguesCount: Int = 0
}
