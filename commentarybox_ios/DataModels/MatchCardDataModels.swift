//
//  MatchCardDataModels.swift
//  commentarybox_ios
//
//  Created by Atharv on 23/01/26.
//

import Foundation
import SwiftUI

struct TeamMatchInfo {
    let name: String
    let shortName: String
    let color: Color
    let score: String
    let overs: String
    let runRate: String
    let logoSystemImage: String 
    let logoUrl: String?
    let altLogoUrl: String?
}

enum BattingSide {
    case team1
    case team2
}

struct LiveMatchCardData {
    let status: String
    let matchType: String
    let team1: TeamMatchInfo
    let team2: TeamMatchInfo
    let stickerText: String
    let bowlerName: String
    let strikerName: String
    let runsMade: String
    let runsRequired: String
    let winProbability: String
    let battingSide: BattingSide
}

struct UpcomingMatchCardData {
    let team1: TeamMatchInfo
    let team2: TeamMatchInfo
    let matchType: String
    let venue: String
    let dateTime: String
}

struct PreviousMatchCardData {
    let id: UUID
    let matchType: String
    let team1: TeamMatchInfo
    let team2: TeamMatchInfo
    let result: String
    let venue: String
    let date: String
}

extension TeamMatchInfo {
    static let dummy = TeamMatchInfo(
        name: "India",
        shortName: "IND",
        color: .appAccent,
        score: "250/4",
        overs: "45.2",
        runRate: "5.5",
        logoSystemImage: "flag.fill",
        logoUrl: nil,
        altLogoUrl: nil
    )
}

extension LiveMatchCardData {
    static let dummy = LiveMatchCardData(
        status: "LIVE",
        matchType: "ODI",
        team1: .dummy,
        team2: TeamMatchInfo(
            name: "Australia",
            shortName: "AUS",
            color: .yellow,
            score: "248/10",
            overs: "50.0",
            runRate: "4.96",
            logoSystemImage: "flag.fill",
            logoUrl: nil,
            altLogoUrl: nil
        ),
        stickerText: "India needs 12 runs to win",
        bowlerName: "M. Starc",
        strikerName: "V. Kohli",
        runsMade: "85(92)",
        runsRequired: "12 runs in 28 balls",
        winProbability: "85%",
        battingSide: .team1
    )
}

extension UpcomingMatchCardData {
    static let dummy = UpcomingMatchCardData(
        team1: .dummy,
        team2: TeamMatchInfo(
            name: "Australia",
            shortName: "AUS",
            color: .yellow,
            score: "0/0",
            overs: "0.0",
            runRate: "0.0",
            logoSystemImage: "flag.fill",
            logoUrl: nil,
            altLogoUrl: nil
        ),
        matchType: "T20I",
        venue: "Wankhede Stadium, Mumbai",
        dateTime: "25 Jan, 7:00 PM"
    )
}
