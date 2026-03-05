import Foundation

struct Team: Codable, Identifiable {
    let id: Int
    let name: String
    let nationalTeam: Bool?
    let logo: String?
    let teamFlag: String?
    let teamCode: String?
    let country: String?
    let homeCity: String?
    let createdAt: Date?
    let leagueId: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case nationalTeam = "national_team"
        case logo
        case teamFlag = "team_flag"
        case teamCode = "team_code"
        case country
        case homeCity = "home_city"
        case createdAt = "created_at"
        case leagueId = "league_id"
    }
}

extension Team {
    static let dummy = Team(
        id: 1,
        name: "India",
        nationalTeam: true,
        logo: nil,
        teamFlag: nil,
        teamCode: "IND",
        country: "India",
        homeCity: nil,
        createdAt: Date(),
        leagueId: nil
    )
}
