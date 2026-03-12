import Foundation
import SwiftUI

@Observable
@MainActor
final class TeamsListViewModel {
    static let shared = TeamsListViewModel()

    var teams: [Team] = []
    var isLoading = false
    var errorMessage: String?
    var searchText = ""

    private let teamsService = BetiFightTeamsService.shared
    private let favoritesStore = BetiFightFavoritesStore.shared
    var favoritesVersion = 0

    var filteredTeams: [Team] {
        guard !searchText.isEmpty else { return teams }
        return teams.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.fullName.localizedCaseInsensitiveContains(searchText) ||
            ($0.city?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.abbreviation?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.division?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var teamsByDivision: [(division: String, teams: [Team])] {
        let grouped = Dictionary(grouping: filteredTeams) { $0.division ?? "Other" }
        return grouped.keys.sorted().compactMap { div in
            guard let t = grouped[div], !t.isEmpty else { return nil }
            return (division: div, teams: t.sorted { $0.name < $1.name })
        }
    }

    private var hasLoadedOnce = false

    private let bfCacheTTL: TimeInterval = 60 * 60
    private let bfStaleThreshold: TimeInterval = 15 * 60

    func loadTeams() async {
        if hasLoadedOnce && !teams.isEmpty { return }

        let ud = UserDefaults.standard
        let cacheKey = BetiFightUserDefaultsKeys.bfTeamsCache

        if !hasLoadedOnce || teams.isEmpty, let data = ud.data(forKey: cacheKey) {
            let decoded = await Task.detached {
                try? JSONDecoder().decode(BfTeamsCachePayload.self, from: data)
            }.value
            if let decoded = decoded, decoded.cachedAt.addingTimeInterval(bfCacheTTL) > Date() {
                teams = decoded.teams
                hasLoadedOnce = true
                isLoading = false
                if decoded.cachedAt.addingTimeInterval(bfStaleThreshold) < Date() {
                    Task { await bfRefreshTeamsInBackground(cacheKey: cacheKey) }
                }
                return
            }
        }

        isLoading = true
        errorMessage = nil
        do {
            let bfTeams = try await teamsService.fetchTeams()
            teams = bfTeams.map { $0.toTeam() }
            hasLoadedOnce = true
            let payload = BfTeamsCachePayload(teams: teams, cachedAt: Date())
            if let data = try? JSONEncoder().encode(payload) {
                Task.detached { UserDefaults.standard.set(data, forKey: cacheKey) }
            }
        } catch {
            errorMessage = error.localizedDescription
            teams = []
        }
        isLoading = false
    }

    private func bfRefreshTeamsInBackground(cacheKey: String) async {
        do {
            let bfTeams = try await teamsService.fetchTeams()
            let list = bfTeams.map { $0.toTeam() }
            teams = list
            let payload = BfTeamsCachePayload(teams: list, cachedAt: Date())
            if let data = try? JSONEncoder().encode(payload) {
                UserDefaults.standard.set(data, forKey: cacheKey)
            }
        } catch { }
    }

    func isFavorite(teamId: String) -> Bool {
        favoritesStore.isFavorite(kind: .team, itemId: teamId)
    }

    func toggleFavorite(team: Team) {
        favoritesStore.toggleFavorite(kind: .team, itemId: team.id, displayName: team.name)
        favoritesVersion += 1
        BetiFightHapticManager.shared.impact(style: .light)
    }
}

private struct BfTeamsCachePayload: Codable {
    let teams: [Team]
    let cachedAt: Date
}
