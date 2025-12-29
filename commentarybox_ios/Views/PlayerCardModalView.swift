//
//  PlayerCardModalView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//

import SwiftUI

struct PlayerCardModalView: View {

    let player: Player
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // MARK: - Dismiss Button
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 8)

                // MARK: - Player Image
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 120, height: 120)

                // MARK: - Name & Role
                VStack(spacing: 6) {
                    Text(player.name)
                        .font(.title)
                        .fontWeight(.bold)

                    Text(player.role)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                // MARK: - Player Information Card
                VStack(alignment: .leading, spacing: 12) {

                    Text("Player Information")
                        .font(.headline)

                    infoRow(title: "Nationality", value: "India")
                    infoRow(title: "Batting Style", value: "Right-handed")
                    infoRow(title: "Bowling Style", value: "Right-arm medium")

                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // MARK: - Career Stats Card
                VStack(alignment: .leading, spacing: 16) {

                    Text("Career Stats")
                        .font(.headline)

                    HStack {
                        statItem(title: "Matches", value: "45")
                        Spacer()
                        statItem(title: "Runs", value: "1234")
                        Spacer()
                        statItem(title: "Wickets", value: "12")
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Spacer(minLength: 20)
            }
            .padding()
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Info Row
    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
        .font(.subheadline)
    }

    // MARK: - Stat Item
    private func statItem(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Preview
#Preview {
    PlayerCardModalView(
        player: Player(name: "Ramandeep Singh", role: "Batter")
    )
}
