import SwiftUI

struct UpcomingMatchCardView: View {
    let matchInfo: MatchInfo
    let upcomingMatch: DBUpcomingMatch
    
    @State private var team1: Team?
    @State private var team2: Team?
    
    var body: some View {
        Group {
            if let t1 = team1, let t2 = team2 {
                UpcomingMatchCard(
                    match: UpcomingMatchCardData(
                        team1: createTeamMatchInfo(for: t1, color: .appAccent),
                        team2: createTeamMatchInfo(for: t2, color: .orange),
                        matchType: matchInfo.matchType ?? "Match",
                        venue: matchInfo.venue ?? "Venue",
                        dateTime: upcomingMatch.date?.formatted(date: .abbreviated, time: .shortened) ?? "TBA"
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
    
    private func createTeamMatchInfo(for team: Team, color: Color) -> TeamMatchInfo {
        return TeamMatchInfo(
            name: team.name,
            shortName: String(team.name.prefix(3)).uppercased(),
            color: color,
            score: "", // No score for upcoming
            overs: "",
            runRate: "",
            logoSystemImage: "flag.fill",
            logoUrl: team.logo
        )
    }
}

#Preview {
    // This requires some mock data which might be hard here, so leaving it simple
    Text("Upcoming Match Card View Preview")
}
