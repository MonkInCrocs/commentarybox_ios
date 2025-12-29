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

    @State private var players: [Player] = []
    @State private var selectedPlayer: Player?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var feedbackTrigger = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .padding()
                } else if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                } else {
                if players.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.secondary.opacity(0.5))
                        Text("No data available")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 100)
                } else {
                    ForEach(players) { player in
                        Button {
                            selectedPlayer = player
                            feedbackTrigger.toggle()
                        } label: {
                            HStack(spacing: 16) {
                                Circle()
                                    .fill(Color.blue.opacity(0.2))
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Text(String(player.firstname?.prefix(1) ?? "P"))
                                            .font(.headline)
                                            .foregroundStyle(.blue)
                                    )

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(player.fullname ?? player.firstname ?? "Unknown Player")
                                        .font(.headline)
                                    
                                    if let pos = player.positionId {
                                        Text("Position ID: \(pos)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary.opacity(0.5))
                            }
                            .padding()
                            .background(.thickMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                        .sensoryFeedback(.impact, trigger: feedbackTrigger)
                    }
                }
                }
            }
            .padding()
        }
        .navigationTitle("\(team.name) • \(format.rawValue)")
        .sheet(item: $selectedPlayer) { player in
            // Assuming PlayerCardModalView is updated to handle the new Player model
            PlayerCardModalView(player: player)
        }
        .task {
            await fetchPlayers()
        }
    }

    private func fetchPlayers() async {
        isLoading = true
        do {
            // Since we don't have a direct team_id in players (instead it's country_id or we need a join),
            // let's assume country_id is used for now or update SupabaseManager to filter correctly.
            // For now, I'll update fetchPlayers to be generic or filtered.
            players = try await SupabaseManager.shared.fetchPlayers()
            // Simple filtering for demonstration if we have countryId
            if let countryId = team.countryId {
                players = players.filter { $0.countryId == countryId }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
