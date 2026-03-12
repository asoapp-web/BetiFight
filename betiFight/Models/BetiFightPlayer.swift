import Foundation

struct BetiFightPlayer: Codable, Identifiable, Equatable {
    let id: String
    let firstName: String
    let lastName: String
    let position: String
    let jerseyNumber: String?
    let height: String?
    let weight: String?
    let teamId: String?
    let college: String?
    let country: String?

    var fullName: String {
        "\(firstName) \(lastName)"
    }
}
