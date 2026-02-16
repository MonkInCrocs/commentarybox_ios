import SwiftUI
import Supabase

struct FavoriteDetailView: View {
    let type: String
    @State private var favoritePlayer: Player?
    @State private var favoriteTeam: Team?
    @State private var nationalTeamDetail: NationalTeamDetail?
    @State private var favoriteIplTeam: Team?
    @State private var iplTeamDetail: IPLTeamDetail?
    
    @State private var isLoading = false
    @State private var activeError: Error?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = activeError {
                ErrorView(error: error) {
                    Task { await loadFavorite() }
                }
            } else {
                content
            }
        }
        .task(id: type) {
            await loadFavorite()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch type {
        case "Player":
            if let player = favoritePlayer {
                playerCard(player)
            } else {
                emptyState(title: "No favorite player selected", icon: "person.fill.viewfinder")
            }
        case "Team":
            if let team = favoriteTeam {
                teamCard(team)
            } else {
                emptyState(title: "No favorite national team selected", icon: "flag.fill")
            }
        case "IPL":
            if let team = favoriteIplTeam {
                teamCard(team)
            } else {
                emptyState(title: "No favorite IPL team selected", icon: "cricket.ball.fill")
            }
        default:
            EmptyView()
        }
    }

    private func playerCard(_ player: Player) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // MARK: - Player Image
                Group {
                    if let photo = player.photo, let url = URL(string: photo) {
                        AsyncImage(url: url) { image in
                            image.resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Circle().fill(Color.gray.opacity(0.1))
                                .overlay(ProgressView())
                        }
                    } else {
                        Circle()
                            .fill(Color.gray.opacity(0.1))
                            .overlay(
                                Text(String(player.name.prefix(1)))
                                    .font(.system(size: 60))
                                    .foregroundStyle(.appAccent)
                            )
                    }
                }
                .frame(width: 120, height: 120)
                .clipShape(Circle())
                .padding(.top)

                // MARK: - Name & Role
                VStack(spacing: 6) {
                    Text(player.name)
                        .font(.appTitle(size: 28))

                    Text(player.role ?? "Player")
                        .font(.appHeadline(size: 18))
                        .foregroundStyle(.secondary)
                }

                // MARK: - Player Information Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("Player Information")
                        .font(.appHeadline(size: 20))

                    infoRow(title: "Role", value: player.role ?? "N/A")
                    infoRow(title: "Batting Style", value: player.battingStyle ?? "N/A")
                    infoRow(title: "Bowling Style", value: player.bowlingStyle ?? "N/A")
                    infoRow(title: "Jersey Number", value: player.jerseyNumber != nil ? "\(player.jerseyNumber!)" : "N/A")
                    infoRow(title: "Injury Status", value: player.injuryStatus ?? "N/A")
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardStroke, lineWidth: 1)
                )

                // MARK: - Stats Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Career Stats")
                        .font(.appHeadline(size: 20))

                    HStack {
                        statItem(title: "Matches", value: "\(player.matchesPlayed ?? 0)")
                        Spacer()
                        statItem(title: "Wickets", value: "\(player.wickets ?? 0)")
                        Spacer()
                        statItem(title: "Avg", value: String(format: "%.2f", player.average ?? 0.0))
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardStroke, lineWidth: 1)
                )
            }
            .padding()
            
            AdBannerView()
                .frame(height: 50)
                .padding(.vertical, 8)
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

    private func statItem(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.appNumber(size: 24))

            Text(title)
                .font(.appCaption(size: 12))
                .foregroundStyle(.secondary)
        }
    }

    private func teamCard(_ team: Team) -> some View {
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
                        }
                    }
                }
                .padding(.top)

                // MARK: - Team Details Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("Team Information")
                        .font(.appHeadline(size: 20))
                    
                    if type == "Team", let detail = nationalTeamDetail {
                        infoRow(title: "Coach", value: detail.currentCoach ?? "N/A")
                        infoRow(title: "ODI World Cups", value: detail.worldCupsOdi != nil ? "\(detail.worldCupsOdi!)" : "0")
                        infoRow(title: "T20 World Cups", value: detail.worldCupsT20 != nil ? "\(detail.worldCupsT20!)" : "0")
                        infoRow(title: "ICC Trophies", value: detail.icctrophies != nil ? "\(detail.icctrophies!)" : "0")
                    } else if type == "IPL", let detail = iplTeamDetail {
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

                // MARK: - Players Section Navigation Link
                NavigationLink {
                    PlayerListView(team: team, format: type == "IPL" ? .ipl : nil)
                } label: {
                    HStack {
                        Text("View Squad")
                            .font(.appBodyBold(size: 17))
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding()
                    .background(Color.appAccent.opacity(0.1))
                    .foregroundColor(.appAccent)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
            }
            .padding()
            
            AdBannerView()
                .frame(height: 50)
                .padding(.vertical, 8)
        }
    }

    private func emptyState(title: String, icon: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            Text(title)
                .font(.appHeadline(size: 18))
                .foregroundColor(.gray)
            
            NavigationLink {
                ProfileView()
            } label: {
                Text("Go to Profile")
                    .font(.appBodyBold(size: 17))
                    .padding()
                    .background(Color.appAccent)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            AdBannerView()
                .frame(height: 50)
                .padding(.vertical, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func loadFavorite() async {
        guard !isLoading else { return }
        isLoading = true
        activeError = nil
        
        do {
            let supabase = SupabaseManager.shared
            
            // Use the centralized profile instead of fetching manually
            guard let profile = supabase.userProfile else {
                isLoading = false
                return
            }
            
            // Fetch specific favorite based on tab
            switch type {
            case "Player":
                if let id = profile.fav_player_id {
                    favoritePlayer = try await supabase.fetchPlayer(id: id)
                } else {
                    favoritePlayer = nil
                }
            case "Team":
                if let id = profile.national_team_id {
                    async let team = supabase.fetchTeam(id: id)
                    async let detail = supabase.fetchNationalTeamDetail(id: id)
                    
                    favoriteTeam = try await team
                    nationalTeamDetail = try await detail
                } else {
                    favoriteTeam = nil
                    nationalTeamDetail = nil
                }
            case "IPL":
                if let id = profile.ipl_team_id {
                    async let team = supabase.fetchTeam(id: id, isIpl: true)
                    async let detail = supabase.fetchIplTeamDetail(id: id)
                    
                    favoriteIplTeam = try await team
                    iplTeamDetail = try await detail
                } else {
                    favoriteIplTeam = nil
                    iplTeamDetail = nil
                }
            default:
                break
            }
        } catch {
            activeError = AppError.from(error)
            print("Error loading favorites:", error)
        }
        
        isLoading = false
    }
}
