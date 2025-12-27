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
                        .fill(.thickMaterial)
                        .aspectRatio(16/9, contentMode: .fit)
                        .frame(maxWidth: .infinity)

                    
                    VStack(alignment: .leading) {
                        Text("Live Match")
                            .font(.title)
                            .fontWeight(.semibold)
                        
                        LiveMatchCard(
                            match: LiveMatch(
                                status: "LIVE",
                                matchType: "IND vs AUS • T20",
                                team1: TeamMatchInfo(
                                    name: "India",
                                    shortName: "IND",
                                    color: .india,
                                    score: "145/3",
                                    overs: "16.2",
                                    runRate: "8.89",
                                    logoSystemImage: "flag.fill"
                                ),
                                team2: TeamMatchInfo(
                                    name: "Australia",
                                    shortName: "AUS",
                                    color: .australiaPrimary,
                                    score: "—",
                                    overs: "—",
                                    runRate: "—",
                                    logoSystemImage: "flag.fill"
                                ),
                                stickerText: "Need 38 from 22 balls",
                                bowlerName: "Mitchell Starc",
                                strikerName: "Virat Kohli",
                                battingSide: .team1
                            )
                        ).padding(.top, 20)
                    }.padding()
                    
                    
                    
                    VStack(alignment: .leading) {
                        Text("Upcoming Match")
                            .font(.title)
                            .fontWeight(.semibold)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(0..<3) { index in
                                    UpcomingMatchCard(
                                        match: UpcomingMatch(
                                            team1: TeamMatchInfo(
                                                name: index % 2 == 0 ? "India" : "England",
                                                shortName: index % 2 == 0 ? "IND" : "ENG",
                                                color: index % 2 == 0 ? .india : .england,
                                                score: "",
                                                overs: "",
                                                runRate: "",
                                                logoSystemImage: "flag.fill"
                                            ),
                                            team2: TeamMatchInfo(
                                                name: index % 2 == 0 ? "Australia" : "Pakistan",
                                                shortName: index % 2 == 0 ? "AUS" : "PAK",
                                                color: index % 2 == 0 ? .australiaPrimary : .pakistan,
                                                score: "",
                                                overs: "",
                                                runRate: "",
                                                logoSystemImage: "flag.fill"
                                            ),
                                            matchType: index % 2 == 0 ? "IND vs AUS • T20" : "ENG vs PAK • ODI",
                                            venue: index % 2 == 0 ? "Wankhede Stadium, Mumbai" : "Lords, London",
                                            dateTime: index % 2 == 0 ? "28 Dec 2025 • 7:30 PM IST" : "30 Dec 2025 • 3:30 PM GMT"
                                        )
                                    )
                                }
                            }
                        }
                        
                    }.padding()
                    
                    RoundedRectangle(cornerRadius: 16)
                                .fill(.thickMaterial)
                                .frame(height: 75)
                                .overlay(
                                    HStack {
                                        Text("Enable Live Activity")
                                            .font(.title2)
                                            .fontWeight(.medium)

                                        Toggle("", isOn: $isEnabled)
    
                                    }
                                    .padding(.horizontal)
                                )
                                .padding(.horizontal)
                    
                    HStack{
                        HomePageButtonComponent(
                            title: "Archives",
                            destination: ArchivesView()
                        )
                        
                        HomePageButtonComponent(
                            title: "Compare",
                            destination: ComparisonView()
                        )
                    }.padding(.horizontal)
                    
                    HomePageButtonComponent(
                        title: "Player Details",
                        destination: PlayerDetailsView()
                    ).padding(.horizontal)
                    
                    HomePageButtonComponent(
                        title: "Match Details",
                        destination: MatchDetailsView()
                    ).padding(.horizontal)
                    
                    HStack{
                        HomePageButtonComponent(
                            title: "Mini Challenges",
                            destination: MiniChallengesView()
                        )
                        
                        HomePageButtonComponent(
                            title: "Intresting Facts",
    
                            destination: IntrestingFactsView()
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
        }
    }
}

#Preview {
    HomeView()
}
