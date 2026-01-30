import SwiftUI

struct PreviousMatchCardView: View {
    let matchInfo: MatchInfo
    let previousMatch: PreviousMatch
    
    @State private var team1: Team?
    @State private var team2: Team?
    @State private var winnerTeam: Team?
    
    var body: some View {
        Group {
            if let t1 = team1, let t2 = team2 {
                PreviousMatchCard(
                    match: PreviousMatchCardData(
                        id: matchInfo.id,
                        matchType: matchInfo.matchType ?? "Match",
                        team1: createTeamMatchInfo(for: t1, isTeam1: true),
                        team2: createTeamMatchInfo(for: t2, isTeam1: false),
                        result: generateResultString(),
                        venue: matchInfo.venue ?? "Venue",
                        date: previousMatch.startTime?.formatted(date: .abbreviated, time: .omitted) ?? ""
                    )
                )
            } else {
                // Loading state card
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
            if let team1Id = matchInfo.team1Id {
                let teams = try await SupabaseManager.shared.fetchTeams()
                team1 = teams.first { $0.id == team1Id }
            }
            if let team2Id = matchInfo.team2Id {
                let teams = try await SupabaseManager.shared.fetchTeams()
                team2 = teams.first { $0.id == team2Id }
            }
            if let winnerId = previousMatch.winnerId {
                let teams = try await SupabaseManager.shared.fetchTeams()
                winnerTeam = teams.first { $0.id == winnerId }
            }
        } catch {
            print("Error fetching teams: \(error)")
        }
    }
    
    private func createTeamMatchInfo(for team: Team, isTeam1: Bool) -> TeamMatchInfo {
        // In a real app, parse previousMatch.finalScore to get actual runs/wickets
        // For now, using placeholder scores to match the UI requirements
        return TeamMatchInfo(
            name: team.name,
            shortName: String(team.name.prefix(3)).uppercased(),
            color: isTeam1 ? .appAccent : .red, // Simple color logic
            score: isTeam1 ? "250/8" : "248/10", // Placeholder
            overs: isTeam1 ? "50.0" : "49.5",    // Placeholder
            runRate: isTeam1 ? "5.00" : "4.96",  // Placeholder
            logoSystemImage: "flag.fill",
            logoUrl: team.logo
        )
    }
    
    private func generateResultString() -> String {
        if let winner = winnerTeam {
            return "\(winner.name) won"
        }
        return "Result Pending"
    }
}
