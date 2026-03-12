import Foundation

extension Notification.Name {
    static let betiFightWatchedDidChange = Notification.Name("BetiFightWatchedDidChange")
}

final class BetiFightWatchedStore {
    static let shared = BetiFightWatchedStore()

    private let userDefaults = UserDefaults.standard
    private let key = BetiFightUserDefaultsKeys.bfWatchedMatches

    private init() {}

    var watchedMatches: [BetiFightWatchedMatchRecord] {
        get {
            guard let data = userDefaults.data(forKey: key),
                  let records = try? JSONDecoder().decode([BetiFightWatchedMatchRecord].self, from: data) else {
                return []
            }
            return records
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                userDefaults.set(data, forKey: key)
                NotificationCenter.default.post(name: .betiFightWatchedDidChange, object: nil)
            }
        }
    }

    func addWatchedMatch(_ record: BetiFightWatchedMatchRecord) {
        var records = self.watchedMatches
        if !records.contains(where: { $0.matchId == record.matchId }) {
            records.append(record)
            self.watchedMatches = records
        }
    }

    func removeWatchedMatch(matchId: String) {
        var records = self.watchedMatches
        records.removeAll { $0.matchId == matchId }
        self.watchedMatches = records
    }

    func isWatched(matchId: String) -> Bool {
        watchedMatches.contains { $0.matchId == matchId }
    }

    func toggleWatched(_ record: BetiFightWatchedMatchRecord) {
        if isWatched(matchId: record.matchId) {
            removeWatchedMatch(matchId: record.matchId)
        } else {
            addWatchedMatch(record)
        }
    }

    func clearAll() {
        userDefaults.removeObject(forKey: key)
    }
}
