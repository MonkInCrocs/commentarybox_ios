import ActivityKit
import WidgetKit
import SwiftUI

struct Commentary_BoxLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MatchLiveActivityAttributes.self) { context in
             // Lock screen/banner UI - Increased spacing for "vs" visibility
            LockScreenWrapper {
                VStack(spacing: 0) {
                    HStack(alignment: .center, spacing: 8) {  // Added spacing
                        // Left Team (Home)
                        TeamView(team: context.state.teams.home)
                            .frame(maxWidth: .infinity)
                        
                        // Center Score - More vertical space
                        VStack(spacing: 6) {  // Increased from 4
                            HStack(alignment: .center, spacing: 12) {  // Increased from 6
                                ScoreView(
                                    scores: context.state.scores,
                                    teamId: context.state.teams.home.id
                                )
                                .frame(minWidth: 50)
                                
                                Text("vs")
                                    .font(.system(size: 16, weight: .black)) // Thicker weight
                                    .foregroundStyle(.white)
                                    .shadow(color: .black.opacity(0.8), radius: 1, x: 0, y: 1) // Added shadow for contrast
                                
                                ScoreView(
                                    scores: context.state.scores,
                                    teamId: context.state.teams.away.id
                                )
                                .frame(minWidth: 50)
                            }
                            
                            Text(context.state.note ?? context.state.status.rawValue)
                                .font(.caption2)
                                .foregroundStyle(.yellow)
                            
                            HStack(spacing: 8) {
                                Text("Inning \(context.state.currentInnings)")
                                    .font(.caption2.bold())
                                
                                if context.state.currentInnings == 2, let target = context.state.target {
                                    Text("|").foregroundStyle(.secondary)
                                    let runsNeeded = max(0, target.runs - getBattingTeamScoreResult(context: context).score)
                                    let ballsRemaining = getBallsRemaining(context: context)
                                    Text("Need \(runsNeeded) in \(ballsRemaining)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.yellow)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Right Team (Away)
                        TeamView(team: context.state.teams.away)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 12)  // Slightly increased
                    .padding(.horizontal, 8)
                }
            } smallContent: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        TeamFlagImage(flagUrl: context.state.teams.home.flag, teamCode: context.state.teams.home.code)
                            .frame(width: 32, height: 22)
                        Spacer(minLength: 8)
                        Text(getScore(scores: context.state.scores, teamId: context.state.teams.home.id))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    HStack {
                        TeamFlagImage(flagUrl: context.state.teams.away.flag, teamCode: context.state.teams.away.code)
                            .frame(width: 32, height: 22)
                        Spacer(minLength: 8)
                        Text(getScore(scores: context.state.scores, teamId: context.state.teams.away.id))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .padding()
            }
            .containerBackground(for: .widget) {
                Color.black  // iOS 18+ tinting support
            }
            .activityBackgroundTint(.black)
            .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI - Fixed image loading
                DynamicIslandExpandedRegion(.leading) {
                    VStack(spacing: 4) {
                        TeamFlagImage(flagUrl: context.state.teams.home.flag, teamCode: context.state.teams.home.code)
                            .frame(width: 44, height: 34)
                        Text(context.state.teams.home.code)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(spacing: 4) {
                        TeamFlagImage(flagUrl: context.state.teams.away.flag, teamCode: context.state.teams.away.code)
                            .frame(width: 44, height: 34)
                        Text(context.state.teams.away.code)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 4) {
                        HStack(spacing: 12) {
                            VStack {
                                Text("\(getScore(scores: context.state.scores, teamId: context.state.teams.home.id))")
                                    .font(.headline)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                Text("(\(getOvers(scores: context.state.scores, teamId: context.state.teams.home.id)))")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Text("vs")
                                .font(.system(size: 16, weight: .black)) // Thicker weight
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.8), radius: 1, x: 0, y: 1) // Added shadow for contrast
                            
                            VStack {
                                Text("\(getScore(scores: context.state.scores, teamId: context.state.teams.away.id))")
                                    .font(.headline)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                Text("(\(getOvers(scores: context.state.scores, teamId: context.state.teams.away.id)))")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal, 4)
                        
                        Text(context.state.note ?? context.state.status.rawValue)
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                        
                        HStack(spacing: 8) {
                            Text("Inning \(context.state.currentInnings)")
                                .font(.caption2.bold())
                            
                            if context.state.currentInnings == 2, let target = context.state.target {
                                Text("|").foregroundStyle(.secondary)
                                let runsNeeded = max(0, target.runs - getBattingTeamScoreResult(context: context).score)
                                let ballsRemaining = getBallsRemaining(context: context)
                                Text("Need \(runsNeeded) in \(ballsRemaining)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.yellow)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            } compactLeading: {
                let battingTeam = getBattingTeam(context: context)
                TeamFlagImage(flagUrl: battingTeam.flag, teamCode: battingTeam.code)
                    .frame(width: 28, height: 20)
            } compactTrailing: {
                let scoreData = getBattingTeamScoreResult(context: context)
                Text("\(scoreData.score)/\(scoreData.wickets)")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 4)
            } minimal: {
                // Not required as per request, but keeping placeholder safe
                 Text("\(getScore(scores: context.state.scores, teamId: context.state.teams.home.id))")
                    .font(.system(size: 14, weight: .bold))
                    .minimumScaleFactor(0.6)
            }
            .keylineTint(.red)
            .widgetURL(URL(string: "commentarybox://match/\(context.state.matchId)"))
        }
        .supplementalActivityFamilies([.small])
    }
    
    // MARK: - Helpers
    
    func getScore(scores: [InningScoreUI], teamId: Int) -> String {
        if let score = scores.first(where: { $0.teamId == teamId }) {
            return "\(score.runs)/\(score.wickets)"
        }
        return "0/0"
    }
    
    func getOvers(scores: [InningScoreUI], teamId: Int) -> String {
        if let score = scores.first(where: { $0.teamId == teamId }) {
            return String(format: "%.1f", score.overs)
        }
        return "0.0"
    }
    
    // Helper to determine Batting Team
    func getBattingTeam(context: ActivityViewContext<MatchLiveActivityAttributes>) -> TeamUI {
        let home = context.state.teams.home
        let away = context.state.teams.away
        let inning = context.state.currentInnings
        
        guard let tossWonId = context.state.tossWonTeamId,
              let elected = context.state.elected else {
            // Fallback if data missing: Assume home bats first (naive fallback)
            return inning == 1 ? home : away
        }
        
        // Logic:
        // Inning 1 Batting Team:
        // - Toss Winner chose Batting -> Toss Winner
        // - Toss Winner chose Bowling -> Other Team
        
        let tossWinnerIsHome = (tossWonId == home.id)
        let electedBatting = (elected.lowercased() == "batting")
        
        var inning1BattingTeam: TeamUI
        if tossWinnerIsHome {
            inning1BattingTeam = electedBatting ? home : away
        } else {
            // Toss winner is away
            inning1BattingTeam = electedBatting ? away : home
        }
        
        if inning == 1 {
            return inning1BattingTeam
        } else {
            // Inning 2 is the other team
            return (inning1BattingTeam.id == home.id) ? away : home
        }
    }
    
    // Helper to get score for the current batting team
    func getBattingTeamScoreResult(context: ActivityViewContext<MatchLiveActivityAttributes>) -> (score: Int, wickets: Int) {
        let battingTeam = getBattingTeam(context: context)
        if let score = context.state.scores.first(where: { $0.teamId == battingTeam.id }) {
            return (score.runs, score.wickets)
        }
        return (0, 0)
    }

    func getBallsRemaining(context: ActivityViewContext<MatchLiveActivityAttributes>) -> Int {
        // Only relevant for 2nd inning (chasing) usually
        // We need the bowling team's overs? No, we need overs played by batting team (2nd inning team)
        let battingTeam = getBattingTeam(context: context)
        
        // Find score for batting team in current inning (checking teamId matches)
        let oversPlayed = context.state.scores.first(where: { $0.teamId == battingTeam.id })?.overs ?? 0.0
        
        let format = context.state.format
        let maxOvers: Double = (format == .t20) ? 20.0 : (format == .odi) ? 50.0 : 20.0 // Default 20
        let totalBalls = Int(maxOvers * 6)
        let completedOvers = Int(oversPlayed)
        let ballsInCurrentOver = Int(round((oversPlayed - Double(completedOvers)) * 10))
        let ballsBowled = (completedOvers * 6) + ballsInCurrentOver
        return max(0, totalBalls - ballsBowled)
    }
}

// MARK: - Subviews

struct TeamFlagImage: View {
    let flagUrl: String
    let teamCode: String
    
    var body: some View {
        Group {
            if let path = WidgetAppGroupHelper.loadFlagPath(teamCode: teamCode),
               let uiImage = UIImage(contentsOfFile: path) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                // Fallback icon while downloading
                Image(systemName: getIconForTeam(teamCode))
                    .font(.title3)
                    .foregroundStyle(.blue)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
    
    func getIconForTeam(_ code: String) -> String {
        switch code.uppercased() {
        case "IND": return "star.circle.fill"
        default: return "flag.fill"
        }
    }
}

struct WidgetAppGroupHelper {
    static let groupId = "group.atharv.choughule.dev.commentarybox-liveactivity"
    
    static func loadFlagPath(teamCode: String) -> String? {
        guard let groupUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupId) else {
            return nil
        }
        let fileUrl = groupUrl.appendingPathComponent("flags").appendingPathComponent("\(teamCode.lowercased()).png")
        return FileManager.default.fileExists(atPath: fileUrl.path) ? fileUrl.path : nil
    }
}



struct TeamView: View {
    let team: TeamUI
    
    var body: some View {
        VStack(spacing: 4) {
            TeamFlagImage(flagUrl: team.flag, teamCode: team.code)
                .frame(width: 42, height: 28)
            Text(team.code)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
    }
}

struct ScoreView: View {
    let scores: [InningScoreUI]
    let teamId: Int
    
    var body: some View {
        if let score = scores.first(where: { $0.teamId == teamId }) {
            VStack(spacing: 1) {
                Text("\(score.runs)/\(score.wickets)")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                Text(String(format: "(%.1f)", score.overs))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
            }
        } else {
            VStack(spacing: 1) {
                Text("0/0").font(.system(size: 19, weight: .regular)).foregroundStyle(.gray)
                Text("(0.0)").font(.system(size: 13, weight: .medium)).foregroundStyle(.gray)
            }
        }
    }
}

// MARK: - Previews

#Preview("Inning 1", as: .dynamicIsland(.expanded), using: MatchLiveActivityAttributes.previewAttributes) {
   Commentary_BoxLiveActivity()
} contentStates: {
    MatchLiveActivityAttributes.previewContentState1
}

#Preview("Inning 2", as: .dynamicIsland(.expanded), using: MatchLiveActivityAttributes.previewAttributes) {
   Commentary_BoxLiveActivity()
} contentStates: {
    MatchLiveActivityAttributes.previewContentState2
}

#Preview("Lock Screen", as: .content, using: MatchLiveActivityAttributes.previewAttributes) {
   Commentary_BoxLiveActivity()
} contentStates: {
    MatchLiveActivityAttributes.previewContentState2
}

extension MatchLiveActivityAttributes {
    static var previewAttributes: MatchLiveActivityAttributes {
        MatchLiveActivityAttributes(matchName: "IND vs ENG", matchId: 12345, leagueId: 999)
    }
    
    static var previewContentState1: MatchLiveActivityAttributes.ContentState {
        MatchLiveActivityAttributes.ContentState(
            matchId: 12345,
            format: .odi,
            status: .live,
            currentInnings: 1,
            teams: TeamsUI(
                home: TeamUI(id: 1, name: "India", code: "IND", flag: ""),
                away: TeamUI(id: 2, name: "England", code: "ENG", flag: "")
            ),
            scores: [
                InningScoreUI(teamId: 1, inning: 1, runs: 154, wickets: 3, overs: 32.4, completed: false),
                InningScoreUI(teamId: 2, inning: 1, runs: 0, wickets: 0, overs: 0.0, completed: false)
            ],
            target: nil,
            meta: MetaUI(round: "Match in progress", startTime: "2026-02-09T18:49:01Z"),
            note: "India batting at 154/3",
            tossWonTeamId: 1,
            elected: "batting"
        )
    }
    
    static var previewContentState2: MatchLiveActivityAttributes.ContentState {
        MatchLiveActivityAttributes.ContentState(
            matchId: 12345,
            format: .t20,
            status: .live,
            currentInnings: 2,
            teams: TeamsUI(
                home: TeamUI(id: 1, name: "India", code: "IND", flag: ""),
                away: TeamUI(id: 2, name: "England", code: "ENG", flag: "")
            ),
            scores: [
                InningScoreUI(teamId: 1, inning: 1, runs: 150, wickets: 8, overs: 20.0, completed: true),
                InningScoreUI(teamId: 2, inning: 2, runs: 80, wickets: 2, overs: 8.4, completed: false)
            ],
            target: TargetUI(runs: 151),
            meta: MetaUI(round: "England chasing 151", startTime: "2026-02-09T18:49:01Z"),
            note: "England need 71 runs in 68 balls",
            tossWonTeamId: 1,
            elected: "batting"
        )
    }
}

struct LockScreenWrapper<MediumContent: View, SmallContent: View>: View {
    @Environment(\.activityFamily) var family
    @ViewBuilder let mediumContent: () -> MediumContent
    @ViewBuilder let smallContent: () -> SmallContent
    
    var body: some View {
        if #available(iOS 17.0, watchOS 10.0, macOS 14.0, *) {
            if family == .small {
                smallContent()
            } else {
                mediumContent()
            }
        } else {
            mediumContent()
        }
    }
}
