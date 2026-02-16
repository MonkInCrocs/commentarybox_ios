import Foundation

struct TeamSpotlightData {
    let teamId: Int
    let name: String
    let logoData: Data?
    let flagData: Data?
    let captain: String
    let coach: String
    let testRank: String
    let odiRank: String
    let t20Rank: String
    
    // Large widget details
    let previousMatch: SpotlightMatch?
    let upcomingMatch: SpotlightMatch?
}

struct SpotlightMatch {
    let team1Name: String
    let team1LogoData: Data?
    let team1Score: String?
    let team2Name: String
    let team2LogoData: Data?
    let team2Score: String?
    let result: String?
    let date: Date?
    let location: String?
}

extension TeamSpotlightData {
    static let placeholder = TeamSpotlightData(
        teamId: 1,
        name: "INDIA",
        logoData: nil,
        flagData: nil,
        captain: "Rohit Sharma",
        coach: "Gautam Gambhir",
        testRank: "1",
        odiRank: "1",
        t20Rank: "1",
        previousMatch: SpotlightMatch(
            team1Name: "IND",
            team1LogoData: nil,
            team1Score: "240/10",
            team2Name: "AUS",
            team2LogoData: nil,
            team2Score: "241/4",
            result: "Australia won by 6 wickets",
            date: Date(),
            location: "Ahmedabad"
        ),
        upcomingMatch: SpotlightMatch(
            team1Name: "IND",
            team1LogoData: nil,
            team1Score: nil,
            team2Name: "NZ",
            team2LogoData: nil,
            team2Score: nil,
            result: nil,
            date: Date().addingTimeInterval(86400 * 2),
            location: "Bengaluru"
        )
    )
}
