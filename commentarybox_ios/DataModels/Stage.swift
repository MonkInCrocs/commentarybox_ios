import Foundation

struct Stage: Codable, Identifiable {
    let id: Int
    let leagueId: Int?
    let seasonId: Int?
    let name: String?
    let code: String?
    let type: String?
    let standings: Bool
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case leagueId = "league_id"
        case seasonId = "season_id"
        case name
        case code
        case type
        case standings
        case updatedAt = "updated_at"
    }
}
