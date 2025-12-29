import Foundation

struct StandingLegend: Codable, Identifiable {
    let id: Int
    let leagueId: Int?
    let seasonId: Int?
    let stageId: Int?
    let position: Int?
    let description: String?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case leagueId = "league_id"
        case seasonId = "season_id"
        case stageId = "stage_id"
        case position
        case description
        case updatedAt = "updated_at"
    }
}
