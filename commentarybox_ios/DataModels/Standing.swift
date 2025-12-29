import Foundation

struct Standing: Codable, Identifiable {
    let id: Int
    let leagueId: Int?
    let seasonId: Int?
    let stageId: Int?
    let teamId: Int?
    let legendId: Int?
    let position: Int?
    let points: Int?
    let played: Int?
    let won: Int?
    let lost: Int?
    let draw: Int?
    let noresult: Int?
    let runsFor: Int?
    let oversFor: Double?
    let runsAgainst: Int?
    let oversAgainst: Double?
    let nettoRunRate: Double?
    let recentForm: String?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case leagueId = "league_id"
        case seasonId = "season_id"
        case stageId = "stage_id"
        case teamId = "team_id"
        case legendId = "legend_id"
        case position
        case points
        case played
        case won
        case lost
        case draw
        case noresult
        case runsFor = "runs_for"
        case oversFor = "overs_for"
        case runsAgainst = "runs_against"
        case oversAgainst = "overs_against"
        case nettoRunRate = "netto_run_rate"
        case recentForm = "recent_form"
        case updatedAt = "updated_at"
    }
}
