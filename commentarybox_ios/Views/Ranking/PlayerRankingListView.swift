import SwiftUI

struct PlayerRankingListView: View {

    let rankings: [PlayerRanking]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(rankings) { ranking in
                NavigationLink {
                    if let player = ranking.player {
                        PlayerDetailFullView(player: player)
                    }
                } label: {
                    HStack(spacing: 16) {
                        Text("\(ranking.position ?? 0)")
                            .font(.appNumber(size: 20))
                            .foregroundStyle(.secondary)
                            .frame(width: 40)

                        Circle()
                            .fill(Color.appAccent.opacity(0.1))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text(String(ranking.player?.name.prefix(1) ?? "P"))
                                    .font(.appBodyBold(size: 24))
                                    .foregroundStyle(.appAccent)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            if let player = ranking.player {
                                Text(player.name)
                                    .font(.appHeadline(size: 17))
                                Text(player.role ?? "Player")
                                    .font(.appCaption(size: 12))
                                    .foregroundStyle(.secondary)
                            } else {
                                Text("Unknown Player")
                                    .font(.appHeadline(size: 17))
                            }
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            if let rating = ranking.rating {
                                Text(String(format: "%.0f", rating))
                                    .font(.appNumber(size: 20))
                            }
                            Text("rating")
                                .font(.appCaption(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.cardStroke, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
            
            AdBannerView()
                .frame(height: 50)
                .padding(.vertical, 8)
        }
    }
}

#Preview {
    PlayerRankingListView(rankings: [
        PlayerRanking(id: 1, playerId: 1, format: "Test", category: "Batting", position: 1, rating: 920, updatedAt: Date(), player: .dummy),
        PlayerRanking(id: 2, playerId: 2, format: "Test", category: "Batting", position: 2, rating: 880, updatedAt: Date(), player: .dummy)
    ])
    .padding()
}
