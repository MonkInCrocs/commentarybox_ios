//
//  HomeView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct HomeView: View {
    
    @State private var isEnabled = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .aspectRatio(16/9, contentMode: .fit)
                        .frame(maxWidth: .infinity)
                    
                    VStack(alignment: .leading) {
                        Text("Live Match")
                            .font(.title)
                            .fontWeight(.semibold)
                            .padding(12)
                        
                        LiveMatchCard()
                            .padding(.horizontal, 10)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Upcoming Match")
                            .font(.title)
                            .fontWeight(.semibold)
                            .padding(12)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(0..<3) { _ in
                                    UpcomingMatchCard()
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        
                    }
                    
                    RoundedRectangle(cornerRadius: 10)
                                .fill(.ultraThinMaterial)
                                .frame(height: 60)
                                .overlay(
                                    HStack {
                                        Text("Enable Live Activity")
                                            .font(.body)
                                            .fontWeight(.medium)

                                        Spacer()

                                        Toggle("", isOn: $isEnabled)
                                            .labelsHidden()
                                            .scaleEffect(0.7)
                                    }
                                    .padding(.horizontal, 10)
                                )
                                .padding(10)
                    
                    HStack{
                        HomePageButtonComponent(
                            title: "Archives",
                            gradient: LinearGradient(
                                colors: [.blue, .mint],
                                startPoint: .topLeading,
                                endPoint: .trailing
                            ),
                            destination: ArchivesView()
                        )
                        
                        HomePageButtonComponent(
                            title: "Position",
                            gradient: LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .topLeading,
                                endPoint: .trailing
                            ),
                            destination: PositionView()
                        )
                    }.padding(.horizontal,10)
                    
                    HomePageButtonComponent(
                        title: "Player Deatils",
                        gradient: LinearGradient(
                            colors: [.green, .pink],
                            startPoint: .topLeading,
                            endPoint: .trailing
                        ),
                        destination: PlayerDetailsView()
                    ).padding(.horizontal,10)
                    
                    HomePageButtonComponent(
                        title: "Match Details",
                        gradient: LinearGradient(
                            colors: [.red, .orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        destination: MatchDetailsView()
                    ).padding(.horizontal,10)
                    
                    HStack{
                        HomePageButtonComponent(
                            title: "Mini Challenges",
                            gradient: LinearGradient(
                                colors: [.red, .orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            destination: MiniChallengesView()
                        )
                        
                        HomePageButtonComponent(
                            title: "Intresting Facts",
                            gradient: LinearGradient(
                                colors: [.red, .orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            destination: IntrestingFactsView()
                        )
                    }.padding(.horizontal,10)

                    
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
        }
    }
}

#Preview {
    HomeView()
}
