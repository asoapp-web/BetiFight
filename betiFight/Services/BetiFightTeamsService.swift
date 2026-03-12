import Foundation

final class BetiFightTeamsService {
    static let shared = BetiFightTeamsService()

    private let apiClient = FootballDataOrgClient.shared

    private init() {}

    func fetchTeams() async throws -> [BetiFightTeam] {
        let response: FootballDataOrgCompetitionsResponse = try await apiClient.fetch(
            endpoint: "competitions?plan=TIER_ONE",
            as: FootballDataOrgCompetitionsResponse.self
        )
        var allTeams: [BetiFightTeam] = []
        let topLeagueIds = [2021, 2014, 2019, 2002]
        for comp in response.competitions where topLeagueIds.contains(comp.id) {
            do {
                let teamsResp: FootballDataOrgTeamsResponse = try await apiClient.fetch(
                    endpoint: "competitions/\(comp.id)/teams",
                    as: FootballDataOrgTeamsResponse.self
                )
                for t in teamsResp.teams {
                    allTeams.append(BetiFightTeam(
                        id: "\(t.id)",
                        name: t.name,
                        fullName: t.name,
                        abbreviation: t.tla,
                        city: t.area.name,
                        conference: nil,
                        division: comp.name,
                        logoURL: t.crest
                    ))
                }
            } catch {
                continue
            }
        }
        return allTeams
    }

    func fetchTeam(id: String) async throws -> BetiFightTeam? {
        let dto: FootballDataOrgTeamDetail = try await apiClient.fetch(
            endpoint: "teams/\(id)",
            as: FootballDataOrgTeamDetail.self
        )
        return BetiFightTeam(
            id: "\(dto.id)",
            name: dto.name,
            fullName: dto.name,
            abbreviation: dto.tla,
            city: dto.area.name,
            conference: nil,
            division: nil,
            logoURL: dto.crest
        )
    }
}
