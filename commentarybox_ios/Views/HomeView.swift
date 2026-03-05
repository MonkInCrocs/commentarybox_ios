import SwiftUI
import RevenueCatUI

struct HomeView: View {
    
    @State private var isEnabled = false
    @StateObject private var viewModel = HomeViewModel()
    @State private var displayPaywall = false
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.scenePhase) var scenePhase
    
    var body: some View {
        ScrollView {
            if let error = viewModel.activeError {
                ErrorView(error: error) {
                    Task { await viewModel.fetchHomeData() }
                }
                .frame(height: 500)
            } else {
                LazyVStack {
                GeometryReader { geometry in
                    ZStack {
                        Color.randomSVGGradient()
                            .mask(
                                Image("Asset 17")
                                    .resizable()
                                    .scaledToFit()
                                    .padding(geometry.size.width * 0.1)
                                    .scaleEffect(1.25)
                            )
                    }
                    .frame(width: geometry.size.width, height: geometry.size.width * 9/16)
                    .background(Color.gray.opacity(0.1))
                }
                .frame(height: UIScreen.screenWidth * 9/16)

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
                            ForEach(viewModel.liveMatches, id: \.matchId) { live in
                                NavigationLink {
                                    MatchDetailsView(matchId: live.matchId, isLive: true)
                                } label: {
                                    HomeLiveMatchCardWrapper(liveMatch: live)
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
                        .accessibilityLabel("See all upcoming matches")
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
                                ForEach(viewModel.upcomingMatches.prefix(3), id: \.matchId) { upcoming in
                                    HomeUpcomingMatchCardWrapper(upcomingMatch: upcoming)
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

                                    Toggle("", isOn: Binding(
                                        get: { isEnabled },
                                        set: { newValue in
                                            if newValue && !subscriptionManager.isPremium {
                                                displayPaywall = true
                                            } else {
                                                isEnabled = newValue
                                            }
                                        }
                                    ))

                                }
                                .padding(.horizontal)
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel("Enable or disable Live Activity")
                            )
                            .padding(.horizontal)
                
                AdBannerView()
                    .frame(height: 50)
                    .padding(.vertical, 8)

                HStack(spacing: 16){
                    HomePageButtonComponent(
                        title: "Insights",
                        assetName: "unique",
                        destination: InsightsView()
                    )
                    .accessibilityLabel("Cricket Insights")
                    
                    HomePageButtonComponent(
                        title: "Mini Challenges",
                        assetName: "mini challenges",
                        destination: MiniChallengesView()
                    )
                    .accessibilityLabel("Cricket Quizzes and Mini Challenges")
                }.padding(.horizontal)
                
                HStack(spacing: 16) {
                    HomePageButtonComponent(
                        title: "Teams",
                        assetName: "Team",
                        destination: TeamsSelectionView()
                    )
                    .accessibilityLabel("Select and view team details")
                    
                    // Empty spacer to maintain grid layout
                    Color.clear
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
                
                /*
                HStack(spacing: 16){
                    HomePageButtonComponent(
                        title: "Teams",
                        assetName: "Team",
                        destination: TeamListView(teamType: "national")
                    )
                    
                    HomePageButtonComponent(
                        title: "Tournament",
                        assetName: "trofy",
                        destination: TournamentView()
                    )
                }.padding(.horizontal)
                */
                
                }
            }
        }
        .onChange(of: isEnabled) { oldValue, newValue in
            Task {
                if newValue {
                     await LiveActivityManager.shared.enablePushToStart()
                } else {
                     await LiveActivityManager.shared.disableLiveActivity()
                }
            }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .active {
                print("🔄 App became active, refreshing home data...")
                Task {
                    await viewModel.fetchHomeData()
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    displayPaywall = true
                } label: {
                    Text("Premium")
                        .font(.headline)
                        .foregroundStyle(.appAccent)
                }
            }
        }
        .sheet(isPresented: $displayPaywall) {
            PaywallView()
        }
        .task {
            await viewModel.fetchHomeData()
        }
        .onAppear {
            self.isEnabled = LiveActivityManager.shared.isActivityEnabled
        }
        .onDisappear {
            viewModel.stopObservations()
        }
    }
}


#Preview {
    NavigationView {
        HomeView()
    }
}
