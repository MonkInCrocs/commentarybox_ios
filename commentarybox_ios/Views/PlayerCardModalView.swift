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
    @State private var careerStats: PlayerCareer?
    @State private var isLoading = false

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
                Group {
                    if let imagePath = player.imagePath, let url = URL(string: imagePath) {
                        AsyncImage(url: url) { image in
                            image.resizable()
                                .scaledToFill()
                        } placeholder: {
                            Circle().fill(Color.white.opacity(0.15))
                        }
                    } else {
                        Circle()
                            .fill(Color.white.opacity(0.15))
                    }
                }
                .frame(width: 120, height: 120)
                .clipShape(Circle())

                // MARK: - Name & Role
                VStack(spacing: 6) {
                    Text(player.fullname ?? player.firstname ?? "Unknown")
                        .font(.title)
                        .fontWeight(.bold)

                    Text(player.battingstyle ?? "Player")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                // MARK: - Player Information Card
                VStack(alignment: .leading, spacing: 12) {

                    Text("Player Information")
                        .font(.headline)

                    infoRow(title: "Date of Birth", value: player.dateofbirth ?? "N/A")
                    infoRow(title: "Gender", value: player.gender?.capitalized ?? "N/A")
                    infoRow(title: "Batting Style", value: player.battingstyle ?? "N/A")
                    infoRow(title: "Bowling Style", value: player.bowlingstyle ?? "N/A")

                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // MARK: - Career Stats Card
                VStack(alignment: .leading, spacing: 16) {

                    Text("Career Stats")
                        .font(.headline)

                    if isLoading {
                        ProgressView()
                    } else if let stats = careerStats {
                        HStack {
                            statItem(title: "Matches", value: "\(stats.matches)")
                            Spacer()
                            statItem(title: "Runs", value: "\(stats.runsScored)")
                            Spacer()
                            statItem(title: "Wickets", value: "\(stats.wickets)")
                        }
                        
                        HStack {
                            statItem(title: "Avg", value: String(format: "%.2f", stats.average))
                            Spacer()
                            statItem(title: "S/R", value: String(format: "%.2f", stats.strikeRate))
                            Spacer()
                            statItem(title: "100s", value: "\(stats.hundreds)")
                        }
                    } else {
                        Text("No career stats available")
                            .foregroundStyle(.secondary)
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
        .task {
            await fetchCareerStats()
        }
    }

    private func fetchCareerStats() async {
        isLoading = true
        do {
            let stats = try await SupabaseManager.shared.fetchPlayerCareer(for: player.id)
            careerStats = stats.first // Taking the first one for now
        } catch {
            print("Error fetching career stats: \(error)")
        }
        isLoading = false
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
    let previewPlayer = Player(
        id: 1,
        countryId: 99,
        firstname: "Ramandeep",
        lastname: "Singh",
        fullname: "Ramandeep Singh",
        imagePath: nil,
        dateofbirth: "1995-01-01",
        gender: "male",
        battingstyle: "Right-hand bat",
        bowlingstyle: "Right-arm medium",
        positionId: nil,
        updatedAt: nil
    )
    return PlayerCardModalView(player: previewPlayer)
}
