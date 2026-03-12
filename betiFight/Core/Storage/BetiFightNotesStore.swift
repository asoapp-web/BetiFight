import Foundation

final class BetiFightNotesStore {
    static let shared = BetiFightNotesStore()

    private let userDefaults = UserDefaults.standard
    private let key = BetiFightUserDefaultsKeys.bfNotes

    private init() {}

    var notes: [Note] {
        get {
            guard let data = userDefaults.data(forKey: key),
                  let notes = try? JSONDecoder().decode([Note].self, from: data) else {
                return []
            }
            return notes.sorted { $0.updatedAt > $1.updatedAt }
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                userDefaults.set(data, forKey: key)
            }
        }
    }

    func add(_ note: Note) {
        var list = notes
        list.removeAll { $0.id == note.id }
        list.insert(note, at: 0)
        notes = list
    }

    func update(_ note: Note) {
        var list = notes
        guard let idx = list.firstIndex(where: { $0.id == note.id }) else {
            add(note)
            return
        }
        var updated = note
        updated.updatedAt = Date()
        list[idx] = updated
        notes = list
    }

    func delete(noteId: String) {
        var list = notes
        list.removeAll { $0.id == noteId }
        notes = list
    }

    func note(byId id: String) -> Note? {
        notes.first { $0.id == id }
    }
}
