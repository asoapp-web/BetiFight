import Foundation

final class BetiFightPlayersService {
    static let shared = BetiFightPlayersService()

    private let apiClient = FootballDataOrgClient.shared

    private init() {}

    func fetchPlayers(teamIds: [String]? = nil, search: String? = nil) async throws -> [BetiFightPlayer] {
        var all: [BetiFightPlayer] = []
        for id in teamIds ?? [] {
            do {
                let dto: FootballDataOrgTeamDetail = try await apiClient.fetch(
                    endpoint: "teams/\(id)",
                    as: FootballDataOrgTeamDetail.self
                )
                for p in dto.squad ?? [] {
                    if p.role == "COACH" { continue }
                    if let bp = p.toBetiFightPlayer(teamId: id) {
                        all.append(bp)
                    }
                }
            } catch {
                continue
            }
        }
        return all
    }
}

extension FootballDataOrgPlayer {
    func toBetiFightPlayer(teamId: String) -> BetiFightPlayer? {
        let parts = name.split(separator: " ", maxSplits: 1)
        let firstName = String(parts.first ?? "")
        let lastName = parts.count > 1 ? String(parts[1]) : ""
        return BetiFightPlayer(
            id: "\(id)",
            firstName: firstName,
            lastName: lastName,
            position: position ?? "Unknown",
            jerseyNumber: shirtNumber.map { "\($0)" },
            height: nil,
            weight: nil,
            teamId: teamId,
            college: nil,
            country: nationality
        )
    }
}
