import SwiftUI

struct TeamDetailView: View {
    let team: Team
    let format: MatchFormat?
    
    @State private var nationalTeamDetail: NationalTeamDetail?
    @State private var iplTeamDetail: IPLTeamDetail?
    @State private var currentCaptain: Player?
    @State private var isLoading = false
    @State private var activeError: Error?

    var body: some View {
        Group {
            if let error = activeError {
                ErrorView(error: error) {
                    Task { await fetchTeamData() }
                }
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                // MARK: - Team Header
                VStack(spacing: 16) {
                    TeamLogoView(
                        logoUrl: team.logo,
                        altLogoUrl: team.teamFlag,
                        systemImage: "flag.fill",
                        size: 150
                    )
                    
                    VStack(spacing: 4) {
                        Text(team.name)
                            .font(.appTitle(size: 32))
                        
                        HStack {
                            Text((team.nationalTeam ?? false) ? "National Team" : "IPL Team")
                                .font(.appHeadline(size: 18))
                                .foregroundColor(.secondary)
                            
                            if let country = team.country {
                                Text("•")
                                    .foregroundColor(.secondary)
                                Text(country)
                                    .font(.appHeadline(size: 18))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding(.top)

                // MARK: - Team Details Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("Team Information")
                        .font(.appHeadline(size: 20))
                        .padding(.bottom, 4)
                    
                    if (team.nationalTeam ?? false), let detail = nationalTeamDetail {
                        if let captain = currentCaptain {
                            playerInfoRow(title: "Captain", player: captain)
                        } else if detail.currentCaptainPlayerId != nil {
                            infoRow(title: "Captain", value: "Loading...")
                        }
                        
                        infoRow(title: "Coach", value: detail.currentCoach ?? "N/A")
                        infoRow(title: "ODI World Cups", value: detail.worldCupsOdi != nil ? "\(detail.worldCupsOdi!)" : "0")
                        infoRow(title: "T20 World Cups", value: detail.worldCupsT20 != nil ? "\(detail.worldCupsT20!)" : "0")
                        infoRow(title: "ICC Trophies", value: detail.icctrophies != nil ? "\(detail.icctrophies!)" : "0")
                    } else if !(team.nationalTeam ?? false), let detail = iplTeamDetail {
                        if let homeCity = team.homeCity {
                            infoRow(title: "Home City", value: homeCity)
                        }
                        infoRow(title: "Owner", value: detail.owner ?? "N/A")
                        infoRow(title: "Stadium", value: detail.stadium ?? "N/A")
                        infoRow(title: "Founded", value: detail.foundedYear != nil ? "\(detail.foundedYear!)" : "N/A")
                        infoRow(title: "Championships", value: detail.championships != nil ? "\(detail.championships!)" : "0")
                    } else {
                        Text("No further details available.")
                            .font(.appBody(size: 15))
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardStroke, lineWidth: 1)
                )
                .padding(.horizontal)

                // MARK: - View Players Button
                NavigationLink {
                    PlayerListView(team: team, format: format)
                } label: {
                    HStack {
                        Image(systemName: "person.3.fill")
                            .font(.title3)
                        
                        Text("View Squad")
                            .font(.appHeadline(size: 18))
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.appAccent)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                }
                
                    Spacer(minLength: 20)
                }
            }
        }
    }
        .navigationTitle(team.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await fetchTeamData()
        }
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
        .font(.appBody(size: 15))
    }
    
    private func playerInfoRow(title: String, player: Player) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            NavigationLink {
                PlayerDetailFullView(player: player)
            } label: {
                HStack(spacing: 4) {
                    Text(player.name)
                        .fontWeight(.semibold)
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                }
                .foregroundStyle(.appAccent)
            }
        }
        .font(.appBody(size: 15))
    }

    private func fetchTeamData() async {
        isLoading = true
        do {
            if team.nationalTeam ?? false {
                let detail = try await SupabaseManager.shared.fetchNationalTeamDetail(id: team.id)
                self.nationalTeamDetail = detail
                if let captainId = detail?.currentCaptainPlayerId {
                    self.currentCaptain = try await SupabaseManager.shared.fetchPlayer(id: captainId)
                }
            } else if !(team.nationalTeam ?? false) {
                self.iplTeamDetail = try await SupabaseManager.shared.fetchIplTeamDetail(id: team.id)
            }
        } catch {
            activeError = AppError.from(error)
        }
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        TeamDetailView(team: .dummy, format: .test)
    }
}
