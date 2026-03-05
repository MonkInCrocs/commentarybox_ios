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

    // New T20 Stats
    let t20MatchesPlayed: Int?
    let t20Runs: Int?
    let t20Wickets: Int?
    let t20Average: Double?
    let t20StrikeRate: Double?
    let t20Fifties: Int?
    let t20Hundreds: Int?

    // New T20i Stats
    let t20iMatchesPlayed: Int?
    let t20iRuns: Int?
    let t20iWickets: Int?
    let t20iAverage: Double?
    let t20iStrikeRate: Double?
    let t20iFifties: Int?
    let t20iHundreds: Int?

    // New ODI Stats
    let odiMatchesPlayed: Int?
    let odiRuns: Int?
    let odiWickets: Int?
    let odiAverage: Double?
    let odiStrikeRate: Double?
    let odiFifties: Int?
    let odiHundreds: Int?

    enum CodingKeys: String, CodingKey {
        case id, name, role, photo, wickets, average
        case nationalTeamId = "national_team_id"
        case iplTeamId = "ipl_team_id"
        case battingStyle = "batting_style"
        case bowlingStyle = "bowling_style"
        case jerseyNumber = "jersey_number"
        case injuryStatus = "injury_status"
        case matchesPlayed = "matches_played"
        case strikeRate = "strike_rate"
        case createdAt = "created_at"

        case t20MatchesPlayed = "t20_matches_played"
        case t20Runs = "t20_runs"
        case t20Wickets = "t20_wickets"
        case t20Average = "t20_average"
        case t20StrikeRate = "t20_strike_rate"
        case t20Fifties = "t20_fifties"
        case t20Hundreds = "t20_hundreds"

        case t20iMatchesPlayed = "t20i_matches_played"
        case t20iRuns = "t20i_runs"
        case t20iWickets = "t20i_wickets"
        case t20iAverage = "t20i_average"
        case t20iStrikeRate = "t20i_strike_rate"
        case t20iFifties = "t20i_fifties"
        case t20iHundreds = "t20i_hundreds"

        case odiMatchesPlayed = "odi_matches_played"
        case odiRuns = "odi_runs"
        case odiWickets = "odi_wickets"
        case odiAverage = "odi_average"
        case odiStrikeRate = "odi_strike_rate"
        case odiFifties = "odi_fifties"
        case odiHundreds = "odi_hundreds"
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
        createdAt: Date(),
        t20MatchesPlayed: 350, t20Runs: 11000, t20Wickets: 4, t20Average: 35.5, t20StrikeRate: 135.0, t20Fifties: 80, t20Hundreds: 8,
        t20iMatchesPlayed: 115, t20iRuns: 4000, t20iWickets: 4, t20iAverage: 52.0, t20iStrikeRate: 138.0, t20iFifties: 37, t20iHundreds: 1,
        odiMatchesPlayed: 280, odiRuns: 13000, odiWickets: 4, odiAverage: 58.0, odiStrikeRate: 93.0, odiFifties: 70, odiHundreds: 50
    )
}
