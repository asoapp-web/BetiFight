import Foundation

struct BetiFightMatch: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let leagueId: String
    let leagueName: String
    let season: Int
    let homeTeamId: String
    let awayTeamId: String
    let homeTeamName: String
    let awayTeamName: String
    let homeTeamLogoURL: String?
    let awayTeamLogoURL: String?
    let date: Date
    let status: Status
    let period: Int
    let time: String?
    let homeScore: Int?
    let awayScore: Int?
    let homeQ1: Int?
    let homeQ2: Int?
    let homeQ3: Int?
    let homeQ4: Int?
    let awayQ1: Int?
    let awayQ2: Int?
    let awayQ3: Int?
    let awayQ4: Int?
    let postseason: Bool

    enum Status: String, Codable {
        case scheduled = "Scheduled"
        case live = "Live"
        case firstQtr = "1st Qtr"
        case secondQtr = "2nd Qtr"
        case halftime = "Halftime"
        case thirdQtr = "3rd Qtr"
        case fourthQtr = "4th Qtr"
        case final = "Final"
        case postponed = "Postponed"

        var isLive: Bool {
            switch self {
            case .live, .firstQtr, .secondQtr, .halftime, .thirdQtr, .fourthQtr:
                return true
            default:
                return false
            }
        }
    }

    var isLive: Bool { status.isLive }
    var isFinished: Bool { status == .final }
    var isUpcoming: Bool { status == .scheduled && date > Date() }
}
