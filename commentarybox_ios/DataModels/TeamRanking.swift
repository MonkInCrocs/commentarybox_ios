import Foundation

struct TeamRanking: Identifiable, Codable {
    let id: UUID
    let teamId: UUID?
    let format: String? // Test, ODI, T20I
    let position: Int?
    let matches: Int?
    let points: Int?
    let rating: Double?
    let updatedAt: Date?
    
    // Joined data
    let team: Team?

    enum CodingKeys: String, CodingKey {
        case id
        case teamId = "team_id"
        case format
        case position
        case matches
        case points
        case rating
        case updatedAt = "updated_at"
        case team = "teams"
    }
}
