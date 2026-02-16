//
//  PositionView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct PositionView: View {
    @StateObject private var viewModel = RankingViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Main Entity Tabs (Teams/Players)
            Picker("Ranking Type", selection: $viewModel.entityType) {
                ForEach(RankingEntityType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.segmented)
            .tint(.appAccent)
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.background)

            ScrollView {
                VStack(spacing: 24) {
                    // Match Formats (Test, ODI, T20I)
                    Picker("Match Format", selection: $viewModel.rankingFormat) {
                        ForEach(RankingMatchFormat.allCases) { format in
                            Text(format.rawValue == "TEST" ? "Test" : format.rawValue)
                                .tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.appAccent)
                    .frame(maxWidth: .infinity)

                    // Player Categories (only for players)
                    if viewModel.entityType == .players {
                        RankingTypeSelectorView(
                            options: PlayerRankingType.allCases,
                            selected: $viewModel.playerType
                        )
                        .sensoryFeedback(.selection, trigger: viewModel.playerType)
                    }

                    if viewModel.isLoading {
                        ProgressView()
                            .padding(.top, 40)
                    } else if let error = viewModel.activeError {
                        ErrorView(error: error) {
                            Task { await viewModel.fetchRankings() }
                        }
                    } else {
                        if viewModel.entityType == .teams {
                            TeamRankingListView(rankings: viewModel.teamRankings)
                        } else {
                            PlayerRankingListView(rankings: viewModel.playerRankings)
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Rankings")
        .task {
            await viewModel.fetchRankings()
        }
    }
}

#Preview {
    NavigationStack {
        PositionView()
    }
}

