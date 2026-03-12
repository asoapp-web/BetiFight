import Foundation

enum FavoriteKind: String, Codable {
    case team
    case league
    case match
}

struct Favorite: Codable, Identifiable, Equatable {
    var id: String { "\(kind.rawValue)_\(itemId)" }
    let kind: FavoriteKind
    let itemId: String
    let displayName: String
    let addedAt: Date
    /// Encoded BetiFightMatch when kind == .match, for navigation to match detail.
    var matchData: Data?

    init(kind: FavoriteKind, itemId: String, displayName: String, addedAt: Date, matchData: Data? = nil) {
        self.kind = kind
        self.itemId = itemId
        self.displayName = displayName
        self.addedAt = addedAt
        self.matchData = matchData
    }

    /// Decoded match when kind == .match.
    func decodedMatch() -> BetiFightMatch? {
        guard kind == .match, let data = matchData else { return nil }
        return try? JSONDecoder().decode(BetiFightMatch.self, from: data)
    }
}
