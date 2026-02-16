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
        let score = isTeam1 ? (previousMatch.team1Runs != nil ? "\(previousMatch.team1Runs!)" : "Score TBD") : (previousMatch.team2Runs != nil ? "\(previousMatch.team2Runs!)" : "Score TBD")
        
        return TeamMatchInfo(
            name: team.name,
            shortName: String(team.name.prefix(3)).uppercased(),
            color: isTeam1 ? .appAccent : .red,
            score: score,
            overs: "Overs TBD",
            runRate: "0.0",
            logoSystemImage: "flag.fill",
            logoUrl: team.logo,
            altLogoUrl: team.teamFlag
        )
    }
    
    private func generateResultString() -> String {
        if let winner = winnerTeam {
            return "\(winner.name) won"
        }
        return "Result Pending"
    }
}
