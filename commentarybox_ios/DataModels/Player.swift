import Foundation

struct Player: Codable, Identifiable, Equatable, Hashable {
    let id: Int
    let name: String
    let nationalTeamId: Int?
    let iplTeamId: Int?
    let role: String?
    let battingStyle: String?
    let bowlingStyle: String?
    let jerseyNumber: Int?
    let photo: String?
    let injuryStatus: String?
    let matchesPlayed: Int?
    let wickets: Int?
    let average: Double?
    let strikeRate: Double?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case nationalTeamId = "national_team_id"
        case iplTeamId = "ipl_team_id"
        case role
        case battingStyle = "batting_style"
        case bowlingStyle = "bowling_style"
        case jerseyNumber = "jersey_number"
        case photo
        case injuryStatus = "injury_status"
        case matchesPlayed = "matches_played"
        case wickets
        case average
        case strikeRate = "strike_rate"
        case createdAt = "created_at"
    }

    static func == (lhs: Player, rhs: Player) -> Bool {
        lhs.id == rhs.id
    }
}

extension Player {
    static let dummy = Player(
        id: 1,
        name: "Virat Kohli",
        nationalTeamId: 1,
        iplTeamId: 1,
        role: "Batsman",
        battingStyle: "Right-hand bat",
        bowlingStyle: "Right-arm medium",
        jerseyNumber: 18,
        photo: nil,
        injuryStatus: "Fit",
        matchesPlayed: 250,
        wickets: 4,
        average: 57.3,
        strikeRate: 93.5,
        createdAt: Date()
    )
}
