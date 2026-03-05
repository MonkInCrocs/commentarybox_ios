import SwiftUI

struct TeamListView: View {

    let teamType: String
    let format: MatchFormat?

    init(teamType: String, format: MatchFormat? = nil) {
        self.teamType = teamType
        self.format = format
    }
    
    init(format: MatchFormat) {
        self.format = format
        self.teamType = format == .ipl ? "ipl" : "national"
    }

    @State private var teams: [Team] = []
    @State private var isLoading = false
    @State private var activeError: Error?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .padding()
                } else if let error = activeError {
                    ErrorView(error: error) {
                        Task { await fetchTeams() }
                    }
                    .padding()
                } else {
                    if teams.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "flag.2.crossed.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(.secondary.opacity(0.5))
                            Text("No data available")
                                .font(.appHeadline(size: 18))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 100)
                    } else {
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            ForEach(teams) { team in
                                NavigationLink {
                                    TeamDetailView(team: team, format: format)
                                } label: {
                                    TeamGridCard(team: team)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.top)
        }
        .navigationTitle(teamType.capitalized)
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .task {
            await fetchTeams()
        }
    }
    private func fetchTeams() async {
        isLoading = true
        do {
            teams = try await SupabaseManager.shared.fetchTeams(type: teamType)
        } catch {
            activeError = AppError.from(error)
        }
        isLoading = false
    }
}

struct TeamGridCard: View {
    let team: Team
    
    var body: some View {
        VStack(spacing: 16) {
            TeamLogoView(
                logoUrl: team.logo,
                altLogoUrl: team.teamFlag,
                systemImage: "flag.fill",
                size: 90
            )
            
            Text(team.teamCode ?? team.name)
                .font(.headline)
                .foregroundColor(.adaptiveText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 170)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardStroke, lineWidth: 1)
        )
    }
}



