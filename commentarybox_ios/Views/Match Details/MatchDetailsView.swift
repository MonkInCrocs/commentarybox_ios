import SwiftUI

struct MatchDetailsView: View {
    let matchId: UUID
    let isLive: Bool
    
    @StateObject private var viewModel = MatchDetailsViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if viewModel.isLoading {
                    LoadingView(message: "Loading Match Details...")
                        .frame(height: 300)
                } else if let error = viewModel.errorMessage {
                    ErrorView(message: error) {
                        Task { await viewModel.fetchMatchDetails(matchId: matchId, isLive: isLive) }
                    }
                    .frame(height: 300)
                } else if let data = viewModel.matchData {
                    // Match Summary / Score Header
                    MatchScoreHeaderView(info: data.info)
                    
                    // --- Team 1 Section ---
                    if let team1Id = data.info.team1Id {
                        TeamStatsSection(
                            teamName: teamName(from: data.info, isTeam1: true),
                            teamId: team1Id,
                            data: data
                        )
                    }
                    
                    // --- Team 2 Section ---
                    if let team2Id = data.info.team2Id {
                        TeamStatsSection(
                            teamName: teamName(from: data.info, isTeam1: false),
                            teamId: team2Id,
                            data: data
                        )
                    }
                    
                    // --- Match Info Section ---
                    MatchInfoSection(info: data.info)
                }
            }
            .padding(.bottom, 30)
        }
        .navigationTitle(viewModel.matchData?.info.matchName ?? "Match Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.fetchMatchDetails(matchId: matchId, isLive: isLive)
        }
    }
    
    private func teamName(from info: MatchInfo, isTeam1: Bool) -> String {
        // Parse "Team A vs Team B" or similar if matchName is standard
        guard let name = info.matchName else { return isTeam1 ? "Team 1" : "Team 2" }
        let components = name.components(separatedBy: " vs ")
        if components.count == 2 {
            return isTeam1 ? components[0] : components[1]
        }
        return isTeam1 ? "Team 1" : "Team 2"
    }
}

// MARK: - Previews

#Preview {
    NavigationStack {
        MatchDetailsView(matchId: UUID(), isLive: false)
    }
}
