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
                Group {
                    if let photo = player.photo, let url = URL(string: photo) {
                        AsyncImage(url: url) { image in
                            image.resizable()
                                .scaledToFill()
                        } placeholder: {
                            Circle().fill(Color.gray.opacity(0.1))
                        }
                    } else {
                        Circle()
                            .fill(Color.gray.opacity(0.1))
                    }
                }
                .frame(width: 120, height: 120)
                .clipShape(Circle())

                // MARK: - Name & Role
                VStack(spacing: 6) {
                    Text(player.name)
                        .font(.appTitle(size: 28))

                    Text(player.role ?? "Player")
                        .font(.appHeadline(size: 18))
                        .foregroundStyle(.secondary)
                }

                // MARK: - Player Information Card
                VStack(alignment: .leading, spacing: 12) {

                    Text("Player Information")
                        .font(.appHeadline(size: 20))

                    infoRow(title: "Role", value: player.role ?? "N/A")
                    infoRow(title: "Batting Style", value: player.battingStyle ?? "N/A")
                    infoRow(title: "Bowling Style", value: player.bowlingStyle ?? "N/A")
                    infoRow(title: "Jersey Number", value: player.jerseyNumber != nil ? "\(player.jerseyNumber!)" : "N/A")
                    infoRow(title: "Injury Status", value: player.injuryStatus ?? "N/A")

                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // MARK: - Stats Card
                VStack(alignment: .leading, spacing: 16) {

                    Text("Career Stats")
                        .font(.appHeadline(size: 20))

                    HStack {
                        statItem(title: "Matches", value: "\(player.matchesPlayed ?? 0)")
                        Spacer()
                        statItem(title: "Wickets", value: "\(player.wickets ?? 0)")
                        Spacer()
                        statItem(title: "Avg", value: String(format: "%.2f", player.average ?? 0.0))
                    }
                    
                    HStack {
                        statItem(title: "S/R", value: String(format: "%.2f", player.strikeRate ?? 0.0))
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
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
        .font(.appBody(size: 15))
    }

    // MARK: - Stat Item
    private func statItem(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.appNumber(size: 24))

            Text(title)
                .font(.appCaption(size: 12))
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Preview
#Preview {
    PlayerCardModalView(player: .dummy)
}
