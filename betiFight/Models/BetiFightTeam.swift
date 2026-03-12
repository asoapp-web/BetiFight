import Foundation

struct BetiFightTeam: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let fullName: String
    let abbreviation: String?
    let city: String?
    let conference: String?
    let division: String?
    let logoURL: String?
}

extension BetiFightTeam {
    func toTeam() -> Team {
        Team(
            id: id,
            name: name,
            fullName: fullName,
            abbreviation: abbreviation,
            city: city,
            conference: conference,
            division: division,
            logoURL: logoURL
        )
    }
}
