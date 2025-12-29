struct MatchHeaderCard: View {

    let match: MatchDetail

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.purple.opacity(0.9),
                    Color.indigo.opacity(0.9)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 12) {

                HStack {
                    Text(match.teamName)
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(match.innings)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    if match.isLive {
                        Text("LIVE")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }

                HStack(alignment: .bottom, spacing: 6) {
                    Text(match.score)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(match.overs)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                Text(match.statusText)
                    .font(.footnote)

                HStack {
                    VStack(alignment: .leading) {
                        Text("CRR")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(match.crr)
                            .font(.headline)
                    }

                    Spacer()

                    VStack(alignment: .leading) {
                        Text("REQ.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(match.req)
                            .font(.headline)
                    }
                }
            }
            .padding()
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
    }
}
