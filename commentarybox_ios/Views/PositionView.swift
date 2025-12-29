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
        VStack(spacing: 0) {
            // Main Entity Tabs (Teams/Players)
            HStack(spacing: 0) {
                ForEach(RankingEntityType.allCases) { type in
                    Button {
                        entityType = type
                    } label: {
                        VStack(spacing: 8) {
                            Text(type.rawValue)
                                .font(.subheadline)
                                .fontWeight(entityType == type ? .bold : .medium)
                                .foregroundStyle(entityType == type ? .primary : .secondary)
                            
                            Rectangle()
                                .fill(entityType == type ? Color.blue : Color.clear)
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
            .sensoryFeedback(.impact, trigger: entityType)

            ScrollView {
                VStack(spacing: 24) {
                    // Match Formats (Test, ODI, T20I)
                    HStack(spacing: 12) {
                        ForEach(RankingMatchFormat.allCases) { format in
                            Button {
                                rankingFormat = format
                            } label: {
                                Text(format.rawValue)
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(rankingFormat == format ? Color.blue : Color.secondary.opacity(0.12))
                                    .foregroundStyle(rankingFormat == format ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 16)
                    .sensoryFeedback(.selection, trigger: rankingFormat)

                    // Player Categories (only for players)
                    if entityType == .players {
                        RankingTypeSelectorView(
                            options: PlayerRankingType.allCases,
                            selected: $playerType
                        )
                        .sensoryFeedback(.selection, trigger: playerType)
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
        }
        .navigationTitle("Rankings")
    }
}

#Preview {
    NavigationStack {
        PositionView()
    }
}

