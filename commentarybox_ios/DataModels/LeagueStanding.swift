import Foundation

struct LeagueStanding: Codable, Identifiable {
    let id: Int64
    let teamId: Int?
    let position: Int
    let points: Int
    let played: Int
    let won: Int
    let lost: Int
    let draw: Int
    let noresult: Int
    let nettoRunRate: Double
    let recentForm: [String]?
    let stageName: String?
    let team: MinimalTeam?
    
    enum CodingKeys: String, CodingKey {
        case id
        case teamId = "team_id"
        case position
        case points
        case played
        case won
        case lost
        case draw
        case noresult
        case nettoRunRate = "netto_run_rate"
        case recentForm = "recent_form"
        case stageName = "stage_name"
        case team = "teams" // Assuming Supabase join return "teams"
    }
}
