//
//  PlayerListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//

import SwiftUI

struct PlayerListView: View {

    let team: Team
    let format: MatchFormat

    @State private var selectedPlayer: Player?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(team.players) { player in
                    Button {
                        selectedPlayer = player
                    } label: {
                        ZStack {
                            LinearGradient(
                                colors: [
                                    team.color.opacity(0.6),
                                    Color.clear
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )

                            HStack {
                                Text(player.name)
                                    .font(.title3)
                                    .fontWeight(.semibold)

                                Spacer()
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
            .padding()
        }
        .navigationTitle("\(team.name) • \(format.rawValue)")
        .sheet(item: $selectedPlayer) { player in
            PlayerCardModalView(player: player)
        }
    }
}
