import Foundation

struct UpcomingMatch: Identifiable {
    let id = UUID()
    let team1Name: String
    let team1LogoData: Data?
    let team2Name: String
    let team2LogoData: Data?
    let startTime: Date
    let matchName: String
    let venueName: String
}

struct UpcomingMatchesData {
    let matches: [UpcomingMatch]
}

extension UpcomingMatch {
    static let placeholder = UpcomingMatch(
        team1Name: "India",
        team1LogoData: nil,
        team2Name: "England",
        team2LogoData: nil,
        startTime: Date().addingTimeInterval(3600 * 5),
        matchName: "IND vs ENG",
        venueName: "Wankhede Stadium"
    )
}

extension UpcomingMatchesData {
    static let placeholder = UpcomingMatchesData(matches: [
        UpcomingMatch(team1Name: "IND", team1LogoData: nil, team2Name: "END", team2LogoData: nil, startTime: Date(), matchName: "IND vs END", venueName: "Wankhede"),
        UpcomingMatch(team1Name: "IND", team1LogoData: nil, team2Name: "END", team2LogoData: nil, startTime: Date().addingTimeInterval(3600 * 24), matchName: "IND vs END", venueName: "Wankhede"),
        UpcomingMatch(team1Name: "IND", team1LogoData: nil, team2Name: "END", team2LogoData: nil, startTime: Date().addingTimeInterval(3600 * 24 * 2), matchName: "IND vs END", venueName: "Wankhede")
    ])
}
