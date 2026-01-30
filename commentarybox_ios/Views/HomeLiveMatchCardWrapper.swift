import SwiftUI

struct HomeLiveMatchCardWrapper: View {
    let matchInfo: MatchInfo
    let liveMatch: DBLiveMatch
    
    @State private var team1: Team?
    @State private var team2: Team?
    
    var body: some View {
        Group {
            if let t1 = team1, let t2 = team2 {
                LiveMatchCard(
                    match: LiveMatchCardData(
                        status: liveMatch.status ?? "LIVE",
                        matchType: matchInfo.matchType ?? "Match",
                        team1: createTeamMatchInfo(for: t1, score: "Live", overs: "Scorecard"),
                        team2: createTeamMatchInfo(for: t2, score: "-", overs: ""),
                        stickerText: "Live Action",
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
            if let team1Id = matchInfo.team1Id {
                let teams = try await SupabaseManager.shared.fetchTeams()
                team1 = teams.first { $0.id == team1Id }
            }
            if let team2Id = matchInfo.team2Id {
                let teams = try await SupabaseManager.shared.fetchTeams()
                team2 = teams.first { $0.id == team2Id }
            }
        } catch {
            print("Error fetching teams: \(error)")
        }
    }
    
    private func createTeamMatchInfo(for team: Team, score: String, overs: String) -> TeamMatchInfo {
        return TeamMatchInfo(
            name: team.name,
            shortName: String(team.name.prefix(3)).uppercased(),
            color: .appAccent,
            score: score,
            overs: overs,
            runRate: "0.0",
            logoSystemImage: "flag.fill",
            logoUrl: team.logo
        )
    }
}
