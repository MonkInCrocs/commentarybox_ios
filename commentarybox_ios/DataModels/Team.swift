//
//  Team.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//

import Foundation
import SwiftUI

struct Team: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
    let logo: String
    let players: [Player]
}

struct Player: Identifiable {
    let id = UUID()
    let name: String
    let role: String
}

enum MatchFormat: String, CaseIterable, Identifiable {
    case t20 = "T20"
    case odi = "ODI"
    case test = "Test"
    case ipl = "IPL"

    var id: String { rawValue }
}

enum RankingEntityType: String, CaseIterable, Identifiable {
    case teams = "Teams"
    case players = "Players"

    var id: String { rawValue }
}

enum PlayerRankingType: String, CaseIterable, Identifiable {
    case batsman = "Batsman"
    case bowler = "Bowler"
    case allRounder = "All-rounder"

    var id: String { rawValue }
}

enum RankingMatchFormat: String, CaseIterable, Identifiable {
    case test = "Test"
    case odi = "ODI"
    case t20i = "T20I"

    var id: String { rawValue }
}

enum DummyData {
    static let teams: [Team] = [
        Team(
            name: "India",
            color: .india,
            logo: "flag.fill",
            players: [
                Player(name: "Virat Kohli", role: "Batsman"),
                Player(name: "Rohit Sharma", role: "Batsman")
            ]
        ),
        Team(
            name: "Australia",
            color: .australiaPrimary,
            logo: "flag.fill",
            players: [
                Player(name: "Steve Smith", role: "Batsman"),
                Player(name: "Mitchell Starc", role: "Bowler")
            ]
        )
    ]
}
