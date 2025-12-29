import SwiftUI

struct PreviousMatchCard: View {
    let match: TournamentMatch // Reusing or will need a new model for previous
    let team1: TeamMatchInfo
    let team2: TeamMatchInfo
    let date: String
    let venue: String
    let result: String

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    team1.color.opacity(0.3),
                    team2.color.opacity(0.3)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )

            VStack(spacing: 12) {
                HStack {
                    VStack {
                        Image(systemName: team1.logoSystemImage)
                            .font(.title2)
                        Text(team1.shortName)
                    }
                    Spacer()
                    Text("VS")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    VStack {
                        Image(systemName: team2.logoSystemImage)
                            .font(.title2)
                        Text(team2.shortName)
                    }
                }

                VStack(spacing: 4) {
                    Text(result)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(date)
                        .font(.caption)
                    Text(venue)
                        .font(.caption2)
                }
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .frame(height: 160)
        .background(.thickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}
