//
//  PlayerListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//

import SwiftUI

struct PlayerListView: View {

    let team: Team
    let format: MatchFormat?

    @State private var players: [Player] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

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
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ], spacing: 12) {
                            ForEach(players) { player in
                                NavigationLink {
                                    PlayerDetailFullView(player: player)
                                } label: {
                                    PlayerGridCard(player: player)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(format != nil ? "\(team.name) • \(format!.rawValue)" : team.name)
        .task {
            await fetchPlayers()
        }
    }

    private func fetchPlayers() async {
        isLoading = true
        do {
            players = try await SupabaseManager.shared.fetchPlayers(for: team.id)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

struct PlayerGridCard: View {
    let player: Player
    
    var body: some View {
        VStack(spacing: 8) {
            Circle()
                .fill(Color.appAccent.opacity(0.1))
                .frame(width: 60, height: 60)
                .overlay(
                    Text(String(player.name.prefix(1)))
                        .font(.title3.bold())
                        .foregroundStyle(.appAccent)
                )
            
            VStack(spacing: 2) {
                Text(player.name)
                    .font(.caption.bold())
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                
                if let role = player.role {
                    Text(role)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 120)
        .padding(8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.appYellow, lineWidth: 1)
        )
    }
}
