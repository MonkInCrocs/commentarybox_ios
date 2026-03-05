import SwiftUI

struct TeamDetailView: View {
    let team: Team
    let format: MatchFormat?

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // MARK: - Team Header
                VStack(spacing: 16) {
                    TeamLogoView(
                        logoUrl: team.logo,
                        altLogoUrl: team.teamFlag,
                        systemImage: "flag.fill",
                        size: 150
                    )
                    
                    VStack(spacing: 8) {
                        Text(team.teamCode ?? team.name)
                            .font(.appTitle(size: 32))
                            .multilineTextAlignment(.center)
                        
                        Text((team.leagueId != 1) ? "National Team" : "IPL Team")
                            .font(.appHeadline(size: 18))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.top, 40)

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
        .navigationTitle(team.teamCode ?? team.name)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.adaptiveBackground.ignoresSafeArea())
    }
}

#Preview {
    NavigationStack {
        TeamDetailView(team: .dummy, format: .test)
    }
}
