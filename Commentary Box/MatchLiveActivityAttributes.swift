
import ActivityKit
import Foundation

struct MatchLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var matchId: Int
        var format: LiveActivityMatchFormat
        var status: LiveActivityMatchStatus
        var currentInnings: Int
        var teams: TeamsUI
        var scores: [InningScoreUI]
        var target: TargetUI?
        var meta: MetaUI
        var note: String? // e.g. "Target 124 runs"
        var tossWonTeamId: Int?
        var elected: String? // "batting" or "bowling"
    }

    // Fixed non-changing properties
    var matchName: String
    var matchId: Int
    var leagueId: Int
}

// MARK: - Supporting Types

enum LiveActivityMatchFormat: String, Codable, Hashable {
    case t20 = "T20"
    case odi = "ODI"
    case test = "TEST"
}

enum LiveActivityMatchStatus: String, Codable, Hashable {
    case live = "LIVE"
    case inningsBreak = "INNINGS_BREAK"
    case completed = "COMPLETED"
    case abandoned = "ABANDONED"
}

struct TeamsUI: Codable, Hashable {
    var home: TeamUI
    var away: TeamUI
}

struct TeamUI: Codable, Hashable {
    var id: Int
    var name: String
    var code: String
    var flag: String
}

struct InningScoreUI: Codable, Hashable {
    var teamId: Int
    var inning: Int
    var runs: Int
    var wickets: Int
    var overs: Double // Changed to Double to support 10.2
    var completed: Bool
}

struct TargetUI: Codable, Hashable {
    var runs: Int
}

struct MetaUI: Codable, Hashable {
    var round: String
    var startTime: String
}
