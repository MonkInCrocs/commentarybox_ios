import SwiftUI

struct MatchDetail {
    let teamName: String
    let innings: String
    let score: String
    let overs: String
    let statusText: String
    let crr: String
    let req: String
    let isLive: Bool
    let batsmen: [BatsmanStat]
    let bowlers: [BowlerStat]
}

struct BatsmanStat: Identifiable {
    let id = UUID()
    let name: String
    let dismissal: String
    let runs: Int
    let balls: Int
    let fours: Int
    let sixes: Int
    let strikeRate: String
}

struct BowlerStat: Identifiable {
    let id = UUID()
    let name: String
    let overs: String
    let maidens: Int
    let runs: Int
    let wickets: Int
    let economy: String
}
