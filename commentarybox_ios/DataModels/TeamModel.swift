import Foundation

struct Team: Codable, Identifiable {
    let id: UUID
    let name: String
    let teamType: String
    let logo: String?
    let country: String?
    let homeCity: String?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case teamType = "team_type"
        case logo
        case country
        case homeCity = "home_city"
        case createdAt = "created_at"
    }
}

extension Team {
    static let dummy = Team(
        id: UUID(),
        name: "India",
        teamType: "national",
        logo: nil,
        country: "India",
        homeCity: nil,
        createdAt: Date()
    )
}
