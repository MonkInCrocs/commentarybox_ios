import SwiftUI

struct TournamentView: View {
    typealias MatchPair = (MatchInfo, PreviousMatch)
    typealias UpcomingPair = (MatchInfo, DBUpcomingMatch)

    @State private var selectedTab: TournamentTab = .upcoming
    @State private var previousMatches: [MatchPair] = []
    @State private var upcomingMatches: [UpcomingPair] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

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
                    } else if let error = errorMessage {
                        errorView(error)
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
                ForEach(previousMatches, id: \.0.id) { pair in
                    NavigationLink {
                        MatchDetailsView(matchId: pair.0.id, isLive: false)
                    } label: {
                        PreviousMatchCardView(matchInfo: pair.0, previousMatch: pair.1)
                    }
                    .buttonStyle(.plain)
                }
            }
        } else {
            if upcomingMatches.isEmpty {
                emptyStateView(icon: "calendar", message: "No upcoming matches")
            } else {
                ForEach(upcomingMatches, id: \.0.id) { pair in
                    UpcomingMatchCardView(matchInfo: pair.0, upcomingMatch: pair.1)
                }
            }
        }
    }
    
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text("Error Loading")
                .font(.appHeadline(size: 18))
            Text(error)
                .font(.appBody(size: 15))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await fetchMatches() }
            }
            .font(.appBodyBold(size: 16))
            .buttonStyle(.bordered)
        }
        .padding(.top, 100)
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
        errorMessage = nil
        do {
            if selectedTab == .previous {
                previousMatches = try await SupabaseManager.shared.fetchPreviousMatches()
            } else {
                upcomingMatches = try await SupabaseManager.shared.fetchUpcomingMatches()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        TournamentView()
    }
}
