//
//  LiveMatchCardDataModel.swift
//  commentarybox_ios
//
//  Created by Atharv  on 24/12/25.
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
    let logoSystemImage: String // replace with URL later
}

enum BattingSide {
    case team1
    case team2
}

struct LiveMatch {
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
