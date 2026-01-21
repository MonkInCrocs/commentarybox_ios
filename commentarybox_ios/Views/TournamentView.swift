//
//  TournamentView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct TournamentView: View {

    @State private var selectedFormat: MatchFormat = .t20
    @State private var selectedStatus: MatchStatus = .live

    private var filteredMatches: [TournamentMatch] {
        TournamentDummyData.matches.filter {
            $0.format == selectedFormat &&
            $0.status == selectedStatus
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Main Format Tabs
            HStack(spacing: 0) {
                ForEach(MatchFormat.allCases) { format in
                    Button {
                        selectedFormat = format
                    } label: {
                        VStack(spacing: 8) {
                            Text(format.rawValue)
                                .font(.subheadline)
                                .fontWeight(selectedFormat == format ? .bold : .medium)
                                .foregroundStyle(selectedFormat == format ? .primary : .secondary)
                            
                            Rectangle()
                                .fill(selectedFormat == format ? Color.blue : Color.clear)
                                .frame(height: 3)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                }
            }
            .padding(.top, 8)
            .background(.background)
            .sensoryFeedback(.impact, trigger: selectedFormat)

            ScrollView {
                VStack(spacing: 24) {
                    
                    // Sub-options: Status
                    HStack(spacing: 12) {
                        ForEach(MatchStatus.allCases) { status in
                            Button {
                                selectedStatus = status
                            } label: {
                                Text(status.rawValue)
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(selectedStatus == status ? Color.blue : Color.secondary.opacity(0.12))
                                    .foregroundStyle(selectedStatus == status ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 16)
                    .sensoryFeedback(.selection, trigger: selectedStatus)

                    if filteredMatches.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "sportscourt")
                                .font(.system(size: 50))
                                .foregroundStyle(.secondary)
                            Text("No data available")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 100)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(filteredMatches) { match in
                                NavigationLink(destination: destinationView(for: match)) {
                                    if selectedStatus == .live {
                                        LiveMatchCard(match: dummyLiveMatch)
                                    } else if selectedStatus == .upcoming {
                                        LiveMatchCard(match: dummyLiveMatch) // Should probably be UpcomingMatchCard
                                    } else {
                                        PreviousMatchCard(
                                            match: match,
                                            team1: dummyTeam1,
                                            team2: dummyTeam2,
                                            date: "20 Jan 2026",
                                            venue: "Melbourne Cricket Ground",
                                            result: "Australia won by 15 runs"
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Tournaments")
    }

    @ViewBuilder
    private func destinationView(for match: TournamentMatch) -> some View {
        if match.status == .upcoming {
            Text("Match not started yet")
                .font(.title3)
                .padding()
        } else {
            MatchDetailsView()
        }
    }
}
    // Helper dummy data for preview/demonstration
    private var dummyTeam1: TeamMatchInfo {
        TeamMatchInfo(name: "India", shortName: "IND", color: .india, score: "245/8", overs: "50.0", runRate: "4.9", logoSystemImage: "flag.fill")
    }
    private var dummyTeam2: TeamMatchInfo {
        TeamMatchInfo(name: "Australia", shortName: "AUS", color: .australiaPrimary, score: "260/7", overs: "50.0", runRate: "5.2", logoSystemImage: "flag.fill")
    }

    private var dummyLiveMatch: LiveMatch {
        LiveMatch(
            status: "LIVE",
            matchType: "IND vs AUS",
            team1: dummyTeam1,
            team2: dummyTeam2,
            stickerText: "IND need 16 off 12 balls",
            bowlerName: "Starc",
            strikerName: "Kohli",
            runsMade: "230",
            runsRequired: "16",
            winProbability: "70%",
            battingSide: .team1
        )
    }

    private var dummyUpcomingMatch: UpcomingMatch {
        UpcomingMatch(team1: dummyTeam1, team2: dummyTeam2, matchType: "T20 Match", venue: "Wankhede Stadium", dateTime: "22 Jan • 7:30 PM")
    }




#Preview {
    TournamentView()
}
