import Foundation
import SwiftUI

@Observable
@MainActor
final class TeamDetailViewModel {
    var team: BetiFightTeam?
    var players: [BetiFightPlayer] = []
    var isLoading = false
    var errorMessage: String?
    var stateVersion = 0

    var currentTeamId: String?
    var currentTeamDisplayName: String?

    private let teamsService = BetiFightTeamsService.shared
    private let playersService = BetiFightPlayersService.shared
    private let favoritesStore = BetiFightFavoritesStore.shared

    func setTeamInfo(id: String, displayName: String?) {
        currentTeamId = id
        currentTeamDisplayName = displayName
    }

    func loadTeam(id: String) async {
        setTeamInfo(id: id, displayName: currentTeamDisplayName)
        isLoading = true
        errorMessage = nil
        do {
            team = try await teamsService.fetchTeam(id: id)
            if let t = team { currentTeamDisplayName = t.name }
        } catch {
            errorMessage = error.localizedDescription
        }
        do {
            players = try await playersService.fetchPlayers(teamIds: [id])
        } catch {
            players = []
        }
        isLoading = false
    }

    func isFavorite() -> Bool {
        let id = team?.id ?? currentTeamId
        guard let id = id else { return false }
        return favoritesStore.isFavorite(kind: .team, itemId: id)
    }

    func toggleFavorite() {
        let id = team?.id ?? currentTeamId
        let name = team?.name ?? currentTeamDisplayName ?? ""
        guard let id = id else { return }
        favoritesStore.toggleFavorite(kind: .team, itemId: id, displayName: name)
        stateVersion += 1
        BetiFightHapticManager.shared.impact(style: .light)
    }
}
