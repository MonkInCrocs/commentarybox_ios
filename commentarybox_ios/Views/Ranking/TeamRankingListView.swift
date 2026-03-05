import SwiftUI

struct TeamRankingListView: View {

    let rankings: [TeamRanking]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(rankings) { ranking in
                HStack(spacing: 16) {
                    Text("\(ranking.position ?? 0)")
                        .font(.appNumber(size: 20))
                        .foregroundStyle(.secondary)
                        .frame(width: 40)

                    if let team = ranking.team {
                        if let logo = team.logo, let url = URL(string: logo) {
                            AsyncImage(url: url) { image in
                                image.resizable()
                                     .aspectRatio(contentMode: .fit)
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 75, height: 75)
                        } else {
                            Image(systemName: "flag.fill")
                                .font(.largeTitle)
                                .foregroundColor(.appAccent)
                                .frame(width: 75)
                        }

                        Text(team.teamCode ?? team.name)
                            .font(.appHeadline(size: 17))
                    } else {
                        Text("Unknown Team")
                            .font(.appHeadline(size: 17))
                            .foregroundStyle(.secondary)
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
            
            AdBannerView()
                .frame(height: 50)
                .padding(.vertical, 8)
        }
    }
}

#Preview {
    TeamRankingListView(rankings: [
        TeamRanking(id: 1, teamId: 1, format: "Test", position: 1, matches: 30, points: 3000, rating: 125, updatedAt: Date(), team: .dummy),
        TeamRanking(id: 2, teamId: 2, format: "Test", position: 2, matches: 28, points: 2800, rating: 115, updatedAt: Date(), team: .dummy)
    ])
    .padding()
}
