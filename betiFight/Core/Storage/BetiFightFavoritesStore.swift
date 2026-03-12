import Foundation

extension Notification.Name {
    static let betiFightFavoritesDidChange = Notification.Name("BetiFightFavoritesDidChange")
}

final class BetiFightFavoritesStore {
    static let shared = BetiFightFavoritesStore()

    private let userDefaults = UserDefaults.standard
    private let key = BetiFightUserDefaultsKeys.bfFavorites

    private init() {}

    var favorites: [Favorite] {
        get {
            guard let data = userDefaults.data(forKey: key),
                  let favorites = try? JSONDecoder().decode([Favorite].self, from: data) else {
                return []
            }
            return favorites
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                userDefaults.set(data, forKey: key)
                NotificationCenter.default.post(name: .betiFightFavoritesDidChange, object: nil)
            }
        }
    }

    func addFavorite(_ favorite: Favorite) {
        var favorites = self.favorites
        if !favorites.contains(where: { $0.id == favorite.id }) {
            favorites.append(favorite)
            self.favorites = favorites
        }
    }

    func removeFavorite(kind: FavoriteKind, itemId: String) {
        var favorites = self.favorites
        favorites.removeAll { $0.kind == kind && $0.itemId == itemId }
        self.favorites = favorites
    }

    func isFavorite(kind: FavoriteKind, itemId: String) -> Bool {
        favorites.contains { $0.kind == kind && $0.itemId == itemId }
    }

    func toggleFavorite(kind: FavoriteKind, itemId: String, displayName: String, matchData: Data? = nil) {
        if isFavorite(kind: kind, itemId: itemId) {
            removeFavorite(kind: kind, itemId: itemId)
        } else {
            addFavorite(Favorite(kind: kind, itemId: itemId, displayName: displayName, addedAt: Date(), matchData: matchData))
        }
    }

    func addMatchFavorite(_ match: BetiFightMatch) {
        let displayName = "\(match.homeTeamName) vs \(match.awayTeamName)"
        let data = try? JSONEncoder().encode(match)
        addFavorite(Favorite(kind: .match, itemId: match.id, displayName: displayName, addedAt: Date(), matchData: data))
    }

    func removeMatchFavorite(matchId: String) {
        removeFavorite(kind: .match, itemId: matchId)
    }

    func isMatchFavorite(matchId: String) -> Bool {
        isFavorite(kind: .match, itemId: matchId)
    }

    func clearAll() {
        userDefaults.removeObject(forKey: key)
    }
}
