import Foundation

struct Team: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let fullName: String
    let abbreviation: String?
    let city: String?
    let conference: String?
    let division: String?
    let logoURL: String?
}
