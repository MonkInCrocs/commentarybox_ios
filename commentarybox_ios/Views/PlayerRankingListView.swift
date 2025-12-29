//
//  PlayerRankingListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct PlayerRankingListView: View {

    let teams: [AvoidConflictTeam]
    let format: RankingMatchFormat
    let type: PlayerRankingType

    @State private var selectedPlayer: AvoidConflictPlayer?

    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(allPlayers.enumerated()), id: \.element.id) { index, player in
                Button {
                    selectedPlayer = player
                } label: {
                    HStack(spacing: 16) {
                        Text("\(index + 1)")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .frame(width: 30)

                        Circle()
                            .fill(Color.blue.opacity(0.1))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Text(String(player.name.prefix(1)))
                                    .font(.headline)
                                    .foregroundStyle(.blue)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(player.name)
                                .font(.headline)
                            Text(player.role)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text("780")
                                .font(.headline)
                            Text("rating")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(.thickMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(item: $selectedPlayer) { player in
            // Use dummy data for this view as well if needed, or pass it 
            // Since PlayerCardModalView now expects the new Player model, 
            // we should probably keep utilizing it but with dummy values or convert.
            // For now, let's just make it not crash.
            Text("Details for \(player.name)")
        }
    }

    private var allPlayers: [AvoidConflictPlayer] {
        teams
            .flatMap { $0.players }
            .filter { $0.role.lowercased().contains(type.rawValue.lowercased()) }
    }
}
