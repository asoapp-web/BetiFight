import Foundation

struct Note: Codable, Identifiable, Equatable {
    var id: String
    var text: String
    var createdAt: Date
    var updatedAt: Date
    /// JPEG data for attached photo.
    var imageData: Data?
    /// Deprecated: no longer used (kept for decoding old notes).
    var videoFileName: String?
    /// Optional link to a match (id + summary for display).
    var linkedMatchId: String?
    var linkedMatchSummary: String?
    /// Optional link to a team (id + name).
    var linkedTeamId: String?
    var linkedTeamName: String?

    init(
        id: String = UUID().uuidString,
        text: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        imageData: Data? = nil,
        videoFileName: String? = nil,
        linkedMatchId: String? = nil,
        linkedMatchSummary: String? = nil,
        linkedTeamId: String? = nil,
        linkedTeamName: String? = nil
    ) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.imageData = imageData
        self.videoFileName = videoFileName
        self.linkedMatchId = linkedMatchId
        self.linkedMatchSummary = linkedMatchSummary
        self.linkedTeamId = linkedTeamId
        self.linkedTeamName = linkedTeamName
    }

    var titlePreview: String {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty { return "New note" }
        let oneLine = t.replacingOccurrences(of: "\n", with: " ")
        if oneLine.count > 60 { return String(oneLine.prefix(60)) + "…" }
        return oneLine
    }
}
