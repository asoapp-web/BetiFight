import Foundation

final class BetiFightFixturesService {
    static let shared = BetiFightFixturesService()

    private let apiClient = FootballDataOrgClient.shared

    private init() {}

    func fetchGames(
        dates: [Date]? = nil,
        teamIds: [String]? = nil,
        season: Int? = nil,
        startDate: Date? = nil,
        endDate: Date? = nil
    ) async throws -> [BetiFightMatch] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        // API accepts limited date range; use 10 days (-3..+6) to avoid HTTP 400
        let targetDates = dates ?? ( stride(from: -3, through: 6, by: 1).compactMap { cal.date(byAdding: .day, value: $0, to: today) }.map { cal.startOfDay(for: $0) } )

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        let dateFrom = formatter.string(from: targetDates.first!)
        let dateTo = formatter.string(from: targetDates.last!)

        var endpoint = "matches?dateFrom=\(dateFrom)&dateTo=\(dateTo)"
        if let ids = teamIds, !ids.isEmpty {
            endpoint += "&competitions=" + ids.joined(separator: ",")
        }

        BetiFightLogger.matches("API request: matches?dateFrom=\(dateFrom)&dateTo=\(dateTo)")
        let response: FootballDataOrgMatchesResponse = try await apiClient.fetch(
            endpoint: endpoint,
            as: FootballDataOrgMatchesResponse.self
        )

        BetiFightLogger.matches("API response: \(response.matches.count) matches")
        if !response.matches.isEmpty {
            let first = response.matches.prefix(5).map(\.utcDate)
            let last = response.matches.suffix(5).map(\.utcDate)
            BetiFightLogger.matches("  Raw utcDate (first 5): \(first)")
            BetiFightLogger.matches("  Raw utcDate (last 5): \(last)")
        }

        var matches = response.matches.map { $0.toBetiFightMatch() }
        if !matches.isEmpty {
            let df = ISO8601DateFormatter()
            df.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            df.timeZone = TimeZone(identifier: "UTC")
            BetiFightLogger.matches("  Decoded dates (first 3, UTC): \(matches.prefix(3).map { df.string(from: $0.date) })")
            BetiFightLogger.matches("  Decoded dates (last 3, UTC): \(matches.suffix(3).map { df.string(from: $0.date) })")
        }
        if let ids = teamIds, !ids.isEmpty {
            matches = matches.filter {
                ids.contains($0.homeTeamId) || ids.contains($0.awayTeamId)
            }
        }
        return matches
    }

    func fetchGame(id: String) async throws -> BetiFightMatch? {
        let dto: FootballDataOrgMatch = try await apiClient.fetch(
            endpoint: "matches/\(id)",
            as: FootballDataOrgMatch.self
        )
        return dto.toBetiFightMatch()
    }
}

extension FootballDataOrgMatch {
    func toBetiFightMatch() -> BetiFightMatch {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(identifier: "UTC")
        let date = formatter.date(from: utcDate) ?? Date()

        let rawStatus = status
        let matchStatus: BetiFightMatch.Status = {
            switch rawStatus {
            case "SCHEDULED": return .scheduled
            case "LIVE", "IN_PLAY": return .live
            case "PAUSED": return .halftime
            case "FINISHED": return .final
            case "POSTPONED", "CANCELLED": return .postponed
            default: return .scheduled
            }
        }()

        let time: String? = {
            if rawStatus == "LIVE" || rawStatus == "IN_PLAY" {
                if let m = minute, m > 0 { return "\(m)'" }
                return "Live"
            }
            if rawStatus == "PAUSED" { return "HT" }
            return nil
        }()

        let season = Int(utcDate.prefix(4)) ?? Calendar.current.component(.year, from: Date())

        return BetiFightMatch(
            id: "\(id)",
            leagueId: "\(competition.id)",
            leagueName: competition.name,
            season: season,
            homeTeamId: "\(homeTeam.id)",
            awayTeamId: "\(awayTeam.id)",
            homeTeamName: homeTeam.name,
            awayTeamName: awayTeam.name,
            homeTeamLogoURL: homeTeam.crest,
            awayTeamLogoURL: awayTeam.crest,
            date: date,
            status: matchStatus,
            period: minute ?? 0,
            time: time,
            homeScore: score?.fullTime?.home,
            awayScore: score?.fullTime?.away,
            homeQ1: nil, homeQ2: nil, homeQ3: nil, homeQ4: nil,
            awayQ1: nil, awayQ2: nil, awayQ3: nil, awayQ4: nil,
            postseason: false
        )
    }
}
