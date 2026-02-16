import Foundation

struct PreviousWidgetMatch: Identifiable {
    let id = UUID()
    let team1Name: String
    let team1LogoData: Data?
    let team1Score: String
    let team2Name: String
    let team2LogoData: Data?
    let team2Score: String
    let resultString: String
    let date: Date
}

struct PreviousMatchesWidgetData {
    let matches: [PreviousWidgetMatch]
}

extension PreviousWidgetMatch {
    static let placeholder = PreviousWidgetMatch(
        team1Name: "India",
        team1LogoData: nil,
        team1Score: "250/8 (50.0)",
        team2Name: "England",
        team2LogoData: nil,
        team2Score: "248/10 (49.5)",
        resultString: "India won by 2 runs",
        date: Date().addingTimeInterval(-86400)
    )
}

extension PreviousMatchesWidgetData {
    static let placeholder = PreviousMatchesWidgetData(matches: [
        PreviousWidgetMatch(
            team1Name: "India",
            team1LogoData: nil,
            team1Score: "250/8",
            team2Name: "England",
            team2LogoData: nil,
            team2Score: "248/10",
            resultString: "Winner: India",
            date: Date().addingTimeInterval(-86400)
        ),
        PreviousWidgetMatch(
            team1Name: "Australia",
            team1LogoData: nil,
            team1Score: "310/4",
            team2Name: "Pakistan",
            team2LogoData: nil,
            team2Score: "210/10",
            resultString: "Winner: Australia",
            date: Date().addingTimeInterval(-86400 * 2)
        ),
        PreviousWidgetMatch(
            team1Name: "South Africa",
            team1LogoData: nil,
            team1Score: "180/9",
            team2Name: "New Zealand",
            team2LogoData: nil,
            team2Score: "181/3",
            resultString: "Winner: New Zealand",
            date: Date().addingTimeInterval(-86400 * 3)
        )
    ])
}
