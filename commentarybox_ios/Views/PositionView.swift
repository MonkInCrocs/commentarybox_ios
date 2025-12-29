//
//  PositionView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct PositionView: View {

    @State private var entityType: RankingEntityType = .teams
    @State private var rankingFormat: RankingMatchFormat = .test
    @State private var playerType: PlayerRankingType = .batsman

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // Teams / Players
                RankingTypeSelectorView(
                    options: RankingEntityType.allCases,
                    selected: $entityType
                )

                // ICC Formats (NO IPL)
                RankingFormatSelectorView(selectedFormat: $rankingFormat)

                // Player Type (only for players)
                if entityType == .players {
                    RankingTypeSelectorView(
                        options: PlayerRankingType.allCases,
                        selected: $playerType
                    )
                }

                if entityType == .teams {
                    TeamRankingListView(
                        teams: DummyData.teams,
                        format: rankingFormat
                    )
                } else {
                    PlayerRankingListView(
                        teams: DummyData.teams,
                        format: rankingFormat,
                        type: playerType
                    )
                }
            }
            .padding()
        }
        .navigationTitle("Rankings")
    }
}

#Preview {
    NavigationStack {
        PositionView()
    }
}

