import SwiftUI

struct HomeView: View {
    
    @State private var isEnabled = false
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        ScrollView {
            LazyVStack {
                ZStack {
                    Color.randomSVGGradient()
                        .mask(
                            Image("Asset 17")
                                .resizable()
                                .scaledToFit()
                                .padding(40)
                                .scaleEffect(1.25)
                        )
                }
                .aspectRatio(16/9, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))

                VStack(alignment: .leading, spacing: 16) {
                    Text("Live Match")
                        .font(.appTitle(size: 28))
                    
                    if viewModel.liveMatches.isEmpty {
                        Text("No live matches at the moment")
                            .font(.appBody(size: 16))
                            .padding()
                            .foregroundStyle(.secondary)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(viewModel.liveMatches, id: \.0.id) { info, live in
                                NavigationLink {
                                    MatchDetailsView(matchId: info.id, isLive: true)
                                } label: {
                                    HomeLiveMatchCardWrapper(matchInfo: info, liveMatch: live)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding()
                
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text("Upcoming Match")
                            .font(.appTitle(size: 24))
                        
                        Spacer()
                        
                        NavigationLink(destination: TournamentView()) {
                            Text("See All")
                                .font(.appBodyBold(size: 15))
                                .foregroundStyle(.appAccent)
                        }
                    }
                    .padding(.horizontal)
                    
                    if viewModel.upcomingMatches.isEmpty {
                        Text("No upcoming matches scheduled")
                            .font(.appBody(size: 16))
                            .padding()
                            .foregroundStyle(.secondary)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(viewModel.upcomingMatches.prefix(3), id: \.0.id) { info, upcoming in
                                    HomeUpcomingMatchCardWrapper(matchInfo: info, upcomingMatch: upcoming)
                                        .frame(width: 320)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical, 8)
                
                RoundedRectangle(cornerRadius: 16)
                            .fill(.thickMaterial)
                            .frame(height: 75)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.cardStroke, lineWidth: 1)
                            )
                            .overlay(
                                HStack {
                                    Text("Enable Live Activity")
                                        .font(.appHeadline(size: 20))

                                    Toggle("", isOn: $isEnabled)

                                }
                                .padding(.horizontal)
                            )
                            .padding(.horizontal)
                
                HStack(spacing: 16){
                    HomePageButtonComponent(
                        title: "Compare",
                        assetName: "Compare",
                        destination: ComparisonView()
                    )
                    
                    HomePageButtonComponent(
                        title: "Insights",
                        assetName: "unique",
                        destination: InsightsView()
                    )
                }.padding(.horizontal)
                
                HStack(spacing: 16){
                    HomePageButtonComponent(
                        title: "Mini Challenges",
                        assetName: "Rules",
                        destination: MiniChallengesView()
                    )
                    
                    HomePageButtonComponent(
                        title: "Teams",
                        assetName: "Team",
                        destination: TeamsSelectionView()
                    )
                }.padding(.horizontal)
                
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                } label: {
                    Text("Premium")
                        .font(.headline)
                }
            }
        }
        .task {
            await viewModel.fetchHomeData()
        }
    }
}


#Preview {
    NavigationView {
        HomeView()
    }
}
