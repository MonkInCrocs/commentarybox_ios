import SwiftUI

struct HomeUpcomingMatchCardWrapper: View {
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
                        matchType: upcomingMatch.matchType,
                        venue: upcomingMatch.venueName ?? "Venue",
                        dateTime: upcomingMatch.startTime?.formatted(date: .abbreviated, time: .shortened) ?? "TBA"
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
            if let team1Id = upcomingMatch.team1Id {
                team1 = try await SupabaseManager.shared.fetchTeam(id: team1Id)
            }
            if let team2Id = upcomingMatch.team2Id {
                team2 = try await SupabaseManager.shared.fetchTeam(id: team2Id)
            }
        } catch {
            print("Error fetching teams: \(error)")
        }
    }
    
    private func createTeamMatchInfo(for team: Team, color: Color) -> TeamMatchInfo {
        return TeamMatchInfo(
            name: team.name,
            shortName: team.teamCode ?? String(team.name.prefix(3)).uppercased(),
            color: color,
            score: "",
            overs: "",
            runRate: "",
            logoSystemImage: "flag.fill",
            logoUrl: team.logo,
            altLogoUrl: team.teamFlag
        )
    }
}
