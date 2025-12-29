import Foundation

struct Season: Codable, Identifiable {
    let id: Int
    let leagueId: Int?
    let name: String?
    let code: String?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case leagueId = "league_id"
        case name
        case code
        case updatedAt = "updated_at"
    }
}
