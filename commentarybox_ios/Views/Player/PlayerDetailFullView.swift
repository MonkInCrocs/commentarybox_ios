import SwiftUI

struct PlayerDetailFullView: View {
    let player: Player
    
    @State private var nationalTeam: Team?
    @State private var iplTeam: Team?
    @State private var isLoadingTeams = false
    
    var body: some View {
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
                                    .font(.system(size: 60, weight: .bold))
                                    .foregroundStyle(.appAccent)
                            )
                    }
                }
                .frame(width: 150, height: 150)
                .clipShape(Circle())
                .padding(.top)

                // MARK: - Name & Role
                VStack(spacing: 6) {
                    Text(player.name)
                        .font(.appTitle(size: 32))

                    Text(player.role ?? "Player")
                        .font(.appHeadline(size: 20))
                        .foregroundStyle(.secondary)
                }

                // MARK: - Player Information Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("Player Information")
                        .font(.appHeadline(size: 20))
                        .padding(.bottom, 4)

                    infoRow(title: "Role", value: player.role ?? "N/A")
                    
                    if let nationalTeam = nationalTeam {
                        teamInfoRow(title: "National Team", team: nationalTeam)
                    } else if player.nationalTeamId != nil {
                        infoRow(title: "National Team", value: "Loading...")
                    }
                    
                    if let iplTeam = iplTeam {
                        teamInfoRow(title: "IPL Team", team: iplTeam)
                    } else if player.iplTeamId != nil {
                        infoRow(title: "IPL Team", value: "Loading...")
                    }
                    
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
                        Spacer()
                        statItem(title: "S/R", value: String(format: "%.2f", player.strikeRate ?? 0.0))
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardStroke, lineWidth: 1)
                )

                AdBannerView()
                    .frame(height: 50)
                    .padding(.vertical, 8)
            }
            .padding()
        }
        .navigationTitle(player.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await fetchTeams()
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
    
    private func teamInfoRow(title: String, team: Team) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            NavigationLink {
                TeamDetailView(team: team, format: nil)
            } label: {
                HStack(spacing: 4) {
                    Text(team.name)
                        .fontWeight(.semibold)
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                }
                .foregroundStyle(.appAccent)
            }
        }
        .font(.appBody(size: 15))
    }

    private func statItem(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.appNumber(size: 18))

            Text(title)
                .font(.appCaption(size: 11))
                .foregroundStyle(.secondary)
        }
    }
    
    private func fetchTeams() async {
        isLoadingTeams = true
        do {
            if let nationalId = player.nationalTeamId {
                self.nationalTeam = try await SupabaseManager.shared.fetchTeam(id: nationalId)
            }
            if let iplId = player.iplTeamId {
                self.iplTeam = try await SupabaseManager.shared.fetchTeam(id: iplId)
            }
        } catch {
            print("Error fetching teams: \(error)")
        }
        isLoadingTeams = false
    }
}

#Preview {
    NavigationStack {
        PlayerDetailFullView(player: .dummy)
    }
}
