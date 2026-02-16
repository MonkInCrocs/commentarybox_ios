import Foundation

struct CountdownMatchData {
    let team1Name: String
    let team1LogoData: Data?
    let team2Name: String
    let team2LogoData: Data?
    let startTime: Date
    let matchName: String
    
    var timeRemaining: TimeInterval {
        startTime.timeIntervalSinceNow
    }
}

extension CountdownMatchData {
    static let placeholder = CountdownMatchData(
        team1Name: "India",
        team1LogoData: nil,
        team2Name: "England",
        team2LogoData: nil,
        startTime: Date().addingTimeInterval(3600 * 24 * 12 + 3600 * 13 + 60 * 12),
        matchName: "NEXT MATCH IN"
    )
}
