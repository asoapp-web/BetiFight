import Foundation

struct BetiFightWatchedMatchRecord: Codable, Equatable, Identifiable {
    var id: String { matchId }
    let matchId: String
    let watchedAt: Date
    let homeTeamId: String
    let awayTeamId: String
    let homeTeamName: String
    let awayTeamName: String
    let homeScore: Int?
    let awayScore: Int?
    let leagueName: String?
}
