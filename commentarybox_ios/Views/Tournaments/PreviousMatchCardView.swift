import SwiftUI

struct PreviousMatchCardView: View {
    let previousMatch: PreviousMatch
    
    @State private var team1: Team?
    @State private var team2: Team?
    @State private var winnerTeam: Team?
    
    var body: some View {
        Group {
            if let t1 = team1, let t2 = team2 {
                PreviousMatchCard(
                    match: PreviousMatchCardData(
                        id: UUID(), // Placeholder since design might expect UUID for UI, but data is Int
                        matchType: previousMatch.matchType ?? "Match",
                        team1: createTeamMatchInfo(for: t1, isTeam1: true),
                        team2: createTeamMatchInfo(for: t2, isTeam1: false),
                        result: generateResultString(),
                        venue: previousMatch.venueName ?? "Venue",
                        date: previousMatch.startTime?.formatted(date: .abbreviated, time: .omitted) ?? ""
                    )
                )
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.1))
                    .frame(height: 160)
                    .overlay(ProgressView())
            }
        }
        .task {
            await fetchTeams()
        }
    }
    
    private func fetchTeams() async {
        do {
            if let team1Id = previousMatch.team1Id {
                team1 = try await SupabaseManager.shared.fetchTeam(id: team1Id)
            }
            if let team2Id = previousMatch.team2Id {
                team2 = try await SupabaseManager.shared.fetchTeam(id: team2Id)
            }
            if let winnerId = previousMatch.winnerId {
                winnerTeam = try await SupabaseManager.shared.fetchTeam(id: winnerId)
            }
        } catch {
            print("Error fetching teams: \(error)")
        }
    }
    
    private func createTeamMatchInfo(for team: Team, isTeam1: Bool) -> TeamMatchInfo {
        let runs = isTeam1 ? previousMatch.team1Runs : previousMatch.team2Runs
        let wickets = isTeam1 ? previousMatch.team1Wickets : previousMatch.team2Wickets
        let score = "\(runs ?? 0)/\(wickets ?? 0)"
        
        let overs = isTeam1 ? previousMatch.team1Overs : previousMatch.team2Overs
        let formattedOvers = String(format: "%.1f", overs ?? 0.0)
        
        return TeamMatchInfo(
            name: team.name,
            shortName: team.teamCode ?? String(team.name.prefix(3)).uppercased(),
            color: isTeam1 ? .appAccent : .red,
            score: score,
            overs: formattedOvers,
            runRate: "0.0",
            logoSystemImage: "flag.fill",
            logoUrl: team.logo,
            altLogoUrl: team.teamFlag
        )
    }
    
    private func generateResultString() -> String {
        if let winner = winnerTeam {
            return "\(winner.teamCode ?? winner.name) won"
        }
        return "Result Pending"
    }
}
