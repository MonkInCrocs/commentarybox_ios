import SwiftUI

struct TournamentView: View {
    @State private var selectedTab: TournamentTab = .upcoming
    @State private var previousMatches: [PreviousMatch] = []
    @State private var upcomingMatches: [DBUpcomingMatch] = []
    @State private var standings: [LeagueStanding] = []
    @State private var isLoading = false
    @State private var activeError: Error?

    enum TournamentTab: String, CaseIterable {
        case previous = "Previous"
        case upcoming = "Upcoming"
        case pointsTable = "Points Table"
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
        .task { 
            InterstitialAdLoader.shared.showAdWithCooldown()
            await fetchMatches() 
        }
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
        switch selectedTab {
        case .previous:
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
        case .upcoming:
            if upcomingMatches.isEmpty {
                emptyStateView(icon: "calendar", message: "No upcoming matches")
            } else {
                ForEach(upcomingMatches) { upcoming in
                    UpcomingMatchCardView(upcomingMatch: upcoming)
                }
            }
        case .pointsTable:
            if standings.isEmpty {
                emptyStateView(icon: "list.number", message: "No standings available")
            } else {
                let groupedStandings = Dictionary(grouping: standings, by: { $0.stageName ?? "Primary Stage" })
                
                // Sort keys by the minimum position in each group to show stages with rank #1 first
                let sortedKeys = groupedStandings.keys.sorted { key1, key2 in
                    let minPos1 = groupedStandings[key1]?.map { $0.position }.min() ?? Int.max
                    let minPos2 = groupedStandings[key2]?.map { $0.position }.min() ?? Int.max
                    return minPos1 < minPos2
                }
                
                ForEach(sortedKeys, id: \.self) { key in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(key)
                            .font(.appHeadline(size: 18))
                            .padding(.top, 8)
                        
                        StandingsTableView(standings: (groupedStandings[key] ?? []).sorted(by: { $0.position < $1.position }))
                    }
                    .padding(.bottom, 16)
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
            switch selectedTab {
            case .previous:
                previousMatches = try await SupabaseManager.shared.fetchPreviousMatches()
            case .upcoming:
                upcomingMatches = try await SupabaseManager.shared.fetchUpcomingMatches()
            case .pointsTable:
                // Hardcoded season ID for now as per api response sample 
                // In production this might come from a selected league/season context
                standings = try await SupabaseManager.shared.fetchStandings(seasonId: 1770)
            }
        } catch {
            activeError = AppError.from(error)
        }
        isLoading = false
    }
}
