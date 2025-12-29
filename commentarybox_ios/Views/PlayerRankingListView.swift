//
//  PlayerRankingListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct PlayerRankingListView: View {

    let teams: [Team]
    let format: RankingMatchFormat
    let type: PlayerRankingType

    @State private var selectedPlayer: Player?

    var body: some View {
        VStack(spacing: 12) {
            ForEach(allPlayers.enumerated(), id: \.element.id) { index, player in
                Button {
                    selectedPlayer = player
                } label: {
                    ZStack {
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )

                        HStack {

                            Text("#\(index + 1)")
                                .font(.title3)
                                .fontWeight(.bold)

                            Text(player.name)
                                .font(.title3)
                                .fontWeight(.semibold)

                            Spacer()

                            Text("780 pts")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)
                    }
                    .frame(height: 75)
                    .background(.thickMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(item: $selectedPlayer) { player in
            PlayerCardModalView(player: player)
        }
    }

    private var allPlayers: [Player] {
        teams
            .flatMap { $0.players }
            .filter { $0.role.lowercased().contains(type.rawValue.lowercased()) }
    }
}
