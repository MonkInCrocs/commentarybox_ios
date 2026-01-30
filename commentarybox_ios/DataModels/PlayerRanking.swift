import Foundation

struct PlayerRanking: Identifiable, Codable {
    let id: UUID
    let playerId: UUID
    let format: String // Test, ODI, T20I
    let category: String // Batting, Bowling, AllRounder
    let position: Int?
    let rating: Double?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case playerId = "player_id"
        case format
        case category
        case position
        case rating
        case updatedAt = "updated_at"
        case player = "players"
    }

    let player: Player?
}
