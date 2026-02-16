import SwiftUI

struct MatchDetailsView: View {
    let matchId: Int
    let isLive: Bool
    
    @StateObject private var viewModel = MatchDetailsViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if viewModel.isLoading {
                    LoadingView(message: "Loading Match Details...")
                        .frame(height: 300)
                } else if let error = viewModel.activeError {
                    ErrorView(error: error) {
                        Task { await viewModel.fetchMatchDetails(matchId: matchId, isLive: isLive) }
                    }
                    .frame(height: 300)
                } else if let data = viewModel.matchData {
                    // Match Summary / Score Header
                    MatchScoreHeaderView(data: data)
                    
                    // --- Team 1 Section ---
                    if let team1Id = data.team1Id {
                        TeamStatsSection(
                            teamName: teamName(from: data, isTeam1: true),
                            teamId: team1Id,
                            data: data
                        )
                    }
                    
                    // --- Team 2 Section ---
                    if let team2Id = data.team2Id {
                        TeamStatsSection(
                            teamName: teamName(from: data, isTeam1: false),
                            teamId: team2Id,
                            data: data
                        )
                    }
                    
                    // --- Match Info Section ---
                    MatchInfoSection(data: data)
                    
                    AdBannerView()
                        .frame(height: 50)
                        .padding(.vertical, 8)
                }
            }
            .padding(.bottom, 30)
        }
        .navigationTitle(viewModel.matchData?.matchType ?? "Match Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.fetchMatchDetails(matchId: matchId, isLive: isLive)
        }
    }
    
    private func teamName(from data: DetailedMatchData, isTeam1: Bool) -> String {
        // Since we don't have a combined name anymore, we just return placeholders
        // or we could fetch team names in the view. For now, using placeholders.
        return isTeam1 ? "Team 1" : "Team 2"
    }
}

// MARK: - Previews

#Preview {
    NavigationStack {
        MatchDetailsView(matchId: 1, isLive: false)
    }
}
