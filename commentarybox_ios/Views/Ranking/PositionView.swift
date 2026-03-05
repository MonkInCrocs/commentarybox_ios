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
            ScrollView {
                VStack(spacing: 24) {
                    // Match Formats (TEST, ODI, T20I)
                    Picker("Match Format", selection: $viewModel.rankingFormat) {
                        ForEach(RankingMatchFormat.allCases) { format in
                            Text(format.rawValue)
                                .tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.appAccent)
                    .frame(maxWidth: .infinity)

                    if viewModel.isLoading {
                        ProgressView()
                            .padding(.top, 40)
                    } else if let error = viewModel.activeError {
                        ErrorView(error: error) {
                            Task { await viewModel.fetchRankings() }
                        }
                    } else {
                        TeamRankingListView(rankings: viewModel.teamRankings)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Rankings")
        .task {
            InterstitialAdLoader.shared.showAdWithCooldown()
            await viewModel.fetchRankings()
        }
    }
}

#Preview {
    NavigationStack {
        PositionView()
    }
}

