import Foundation

struct NationalTeamDetail: Codable {
    let teamId: Int
    let worldCupsOdi: Int?
    let worldCupsT20: Int?
    let icctrophies: Int?
    let currentCaptainPlayerId: Int?
    let currentCoach: String?

    enum CodingKeys: String, CodingKey {
        case teamId = "team_id"
        case worldCupsOdi = "world_cups_odi"
        case worldCupsT20 = "world_cups_t20"
        case icctrophies = "icc_trophies"
        case currentCaptainPlayerId = "current_captain_player_id"
        case currentCoach = "current_coach"
    }
}

struct IPLTeamDetail: Codable {
    let teamId: Int
    let owner: String?
    let foundedYear: Int?
    let championships: Int?
    let stadium: String?

    enum CodingKeys: String, CodingKey {
        case teamId = "team_id"
        case owner
        case foundedYear = "founded_year"
        case championships
        case stadium
    }
}
