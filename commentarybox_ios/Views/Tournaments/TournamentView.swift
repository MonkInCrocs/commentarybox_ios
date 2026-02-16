import SwiftUI

struct TournamentView: View {
    @State private var selectedTab: TournamentTab = .upcoming
    @State private var previousMatches: [PreviousMatch] = []
    @State private var upcomingMatches: [DBUpcomingMatch] = []
    @State private var isLoading = false
    @State private var activeError: Error?

    enum TournamentTab: String, CaseIterable {
        case previous = "Previous"
        case upcoming = "Upcoming"
    }

    var body: some View {
        VStack(spacing: 0) {
            tabSelector
            
            ScrollView {
                VStack(spacing: 16) {
                    if isLoading {
                        ProgressView().padding(.top, 40)
                    } else if let error = activeError {
                        ErrorView(error: error) {
                            Task { await fetchMatches() }
                        }
                    } else {
                        contentView
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Tournaments")
        .task { await fetchMatches() }
        .onChange(of: selectedTab) { _, _ in Task { await fetchMatches() } }
    }
    
    @ViewBuilder
    private var tabSelector: some View {
        Picker("Tournament Tab", selection: $selectedTab) {
            ForEach(TournamentTab.allCases, id: \.self) { tab in
                Text(tab.rawValue)
                    .font(.appBodyBold(size: 16))
                    .tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .tint(.appAccent)
        .frame(maxWidth: .infinity)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }

    @ViewBuilder
    private var contentView: some View {
        if selectedTab == .previous {
            if previousMatches.isEmpty {
                emptyStateView(icon: "sportscourt", message: "No previous matches")
            } else {
                ForEach(previousMatches) { match in
                    NavigationLink {
                        MatchDetailsView(matchId: match.matchId, isLive: false)
                    } label: {
                        PreviousMatchCardView(previousMatch: match)
                    }
                    .buttonStyle(.plain)
                }
            }
        } else {
            if upcomingMatches.isEmpty {
                emptyStateView(icon: "calendar", message: "No upcoming matches")
            } else {
                ForEach(upcomingMatches) { upcoming in
                    UpcomingMatchCardView(upcomingMatch: upcoming)
                }
            }
        }
    }
    
    private func emptyStateView(icon: String, message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            Text(message)
                .font(.appHeadline(size: 18))
                .foregroundStyle(.secondary)
        }
        .padding(.top, 100)
    }

    private func fetchMatches() async {
        isLoading = true
        activeError = nil
        do {
            if selectedTab == .previous {
                previousMatches = try await SupabaseManager.shared.fetchPreviousMatches()
            } else {
                upcomingMatches = try await SupabaseManager.shared.fetchUpcomingMatches()
            }
        } catch {
            activeError = AppError.from(error)
        }
        isLoading = false
    }
}
