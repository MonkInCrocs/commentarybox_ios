import Foundation

struct PlayerCareer: Codable, Identifiable {
    let careerId: Int
    let playerId: Int
    let type: String
    let matches: Int
    let innings: Int
    let runsScored: Int
    let notOuts: Int
    let highestInningScore: Int
    let strikeRate: Double
    let ballsFaced: Int
    let average: Double
    let fourX: Int
    let sixX: Int
    let fifties: Int
    let hundreds: Int
    let wickets: Int
    let runsConceded: Int
    let economy: Double
    let overs: Double
    let updatedAt: Date?

    var id: Int { careerId }

    enum CodingKeys: String, CodingKey {
        case careerId = "career_id"
        case playerId = "player_id"
        case type
        case matches
        case innings
        case runsScored = "runs_scored"
        case notOuts = "not_outs"
        case highestInningScore = "highest_inning_score"
        case strikeRate = "strike_rate"
        case ballsFaced = "balls_faced"
        case average
        case fourX = "four_x"
        case sixX = "six_x"
        case fifties
        case hundreds
        case wickets
        case runsConceded = "runs_conceded"
        case economy
        case overs
        case updatedAt = "updated_at"
    }
}
