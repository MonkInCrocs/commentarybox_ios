//
//  MatchDetail.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//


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
    let teamPrimaryColor: Color
    let teamSecondaryColor: Color?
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

enum MatchStatus: String, CaseIterable, Identifiable {
    case previous = "Previous"
    case live = "Live"
    case upcoming = "Upcoming"

    var id: String { rawValue }
}

struct TournamentMatch: Identifiable {
    let id = UUID()
    let title: String          // "IND vs AUS"
    let format: MatchFormat
    let status: MatchStatus
}

enum TournamentDummyData {
    static let matches: [TournamentMatch] = [
        // Live
        TournamentMatch(title: "IND vs AUS", format: .odi, status: .live),
        TournamentMatch(title: "ENG vs SA", format: .t20, status: .live),

        // Previous
        TournamentMatch(title: "IND vs PAK", format: .t20, status: .previous),
        TournamentMatch(title: "AUS vs NZ", format: .test, status: .previous),

        // Upcoming
        TournamentMatch(title: "CSK vs MI", format: .ipl, status: .upcoming),
        TournamentMatch(title: "RCB vs KKR", format: .ipl, status: .upcoming)
    ]
}


enum MatchDummyData {
    static let match = MatchDetail(
        teamName: "IND",
        innings: "2nd Innings",
        score: "266/4",
        overs: "(45/50)",
        statusText: "INDIA need 45 to win in 30 balls.",
        crr: "5.91",
        req: "9.00",
        isLive: true,
        teamPrimaryColor: .india,
        teamSecondaryColor: nil,
        batsmen: [
            BatsmanStat(name: "Rohit SHARMA", dismissal: "c Smith b Hazlewood", runs: 49, balls: 40, fours: 3, sixes: 3, strikeRate: "122.5"),
            BatsmanStat(name: "Yashasvi JAISWAL", dismissal: "b Starc", runs: 49, balls: 40, fours: 3, sixes: 3, strikeRate: "122.5"),
            BatsmanStat(name: "Virat KOHLI", dismissal: "Not Out", runs: 89, balls: 90, fours: 10, sixes: 3, strikeRate: "98.89"),
            BatsmanStat(name: "Hardik PANDYA", dismissal: "Not Out", runs: 49, balls: 40, fours: 3, sixes: 3, strikeRate: "122.5")
        ],
        bowlers: [
            BowlerStat(name: "Mitchell STARC*", overs: "9", maidens: 1, runs: 52, wickets: 0, economy: "6.77"),
            BowlerStat(name: "Josh HAZLEWOOD", overs: "8", maidens: 2, runs: 45, wickets: 1, economy: "5.62"),
            BowlerStat(name: "Scott BOLAND", overs: "8", maidens: 2, runs: 45, wickets: 1, economy: "5.62"),
            BowlerStat(name: "Michael NESER", overs: "8", maidens: 2, runs: 45, wickets: 1, economy: "5.62")
        ]
    )
}

