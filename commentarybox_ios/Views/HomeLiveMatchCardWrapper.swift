import SwiftUI

struct HomeLiveMatchCardWrapper: View {
    let liveMatch: DBLiveMatch
    
    @State private var team1: Team?
    @State private var team2: Team?
    
    var body: some View {
        Group {
            if let t1 = team1, let t2 = team2 {
                LiveMatchCard(
                    match: LiveMatchCardData(
                        status: liveMatch.status ?? "LIVE",
                        matchType: liveMatch.matchType ?? "Match",
                        team1: createTeamMatchInfo(for: t1, score: "\(liveMatch.team1Runs ?? 0)/\(liveMatch.team1Wickets ?? 0)", overs: "\(liveMatch.team1Overs ?? 0.0)"),
                        team2: createTeamMatchInfo(for: t2, score: "\(liveMatch.team2Runs ?? 0)/\(liveMatch.team2Wickets ?? 0)", overs: "\(liveMatch.team2Overs ?? 0.0)"),
                        stickerText: liveMatch.status ?? "Live Action",
                        bowlerName: "Bowler",
                        strikerName: "Batsman",
                        runsMade: "50",
                        runsRequired: "100",
                        winProbability: "50%",
                        battingSide: .team1
                    )
                )
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.1))
                    .frame(height: 180)
                    .overlay(ProgressView())
            }
        }
        .task {
            await fetchTeams()
        }
    }
    
    private func fetchTeams() async {
        do {
            if let team1Id = liveMatch.team1Id {
                team1 = try await SupabaseManager.shared.fetchTeam(id: team1Id)
            }
            if let team2Id = liveMatch.team2Id {
                team2 = try await SupabaseManager.shared.fetchTeam(id: team2Id)
            }
        } catch {
            print("Error fetching teams: \(error)")
        }
    }
    
    private func createTeamMatchInfo(for team: Team, score: String, overs: String) -> TeamMatchInfo {
        return TeamMatchInfo(
            name: team.name,
            shortName: team.teamCode ?? String(team.name.prefix(3)).uppercased(),
            color: .appAccent,
            score: score,
            overs: overs,
            runRate: "0.0",
            logoSystemImage: "flag.fill",
            logoUrl: team.logo,
            altLogoUrl: team.teamFlag
        )
    }
}
