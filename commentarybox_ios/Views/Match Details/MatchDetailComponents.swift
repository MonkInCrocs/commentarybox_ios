import SwiftUI

// MARK: - Fall of Wickets View
struct FallOfWicketsView: View {
    let wickets: [Wicket]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fall of Wickets")
                .font(.appHeadline(size: 20))
                .padding(.horizontal)

            VStack(spacing: 0) {
                header
                Divider()
                
                ForEach(wickets) { wicket in
                    HStack {
                        Text(wicket.player?.name ?? "Unknown")
                            .font(.appBody(size: 15))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text("\(wicket.score ?? 0)-\(wickets.firstIndex(where: { $0.id == wicket.id }) ?? 0 + 1)")
                            .font(.appNumber(size: 15))
                            .frame(width: 80, alignment: .center)
                        
                        Text(String(format: "%.1f", wicket.over ?? 0.0))
                            .font(.appNumber(size: 15))
                            .frame(width: 80, alignment: .trailing)
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }

    private var header: some View {
        HStack {
            Text("Batter").frame(maxWidth: .infinity, alignment: .leading)
            Text("Score").frame(width: 80, alignment: .center)
            Text("Over").frame(width: 80, alignment: .trailing)
        }
        .font(.appCaption(size: 12))
        .foregroundColor(.gray)
        .padding(.bottom, 8)
    }
}

// MARK: - Powerplays View
struct PowerplaysView: View {
    let powerplays: [Powerplay]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Powerplays")
                .font(.appHeadline(size: 20))
                .padding(.horizontal)

            VStack(spacing: 0) {
                header
                Divider()
                
                ForEach(powerplays) { pp in
                    HStack {
                        Text(pp.status ?? "mandatory")
                            .font(.appBody(size: 15))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text("\(Int(pp.over ?? 0.1)) - \(Int(pp.over ?? 6))")
                            .font(.appNumber(size: 15))
                            .frame(width: 80, alignment: .center)
                        
                        Text("\(pp.runs ?? 0)")
                            .font(.appNumber(size: 15))
                            .frame(width: 80, alignment: .trailing)
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }

    private var header: some View {
        HStack {
            Text("Powerplays").frame(maxWidth: .infinity, alignment: .leading)
            Text("Overs").frame(width: 80, alignment: .center)
            Text("Runs").frame(width: 80, alignment: .trailing)
        }
        .font(.appCaption(size: 12))
        .foregroundColor(.gray)
        .padding(.bottom, 8)
    }
}

// MARK: - Partnerships View
struct PartnershipsView: View {
    let partnerships: [Partnership]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Partnerships")
                .font(.appHeadline(size: 20))
                .padding(.horizontal)

            VStack(spacing: 12) {
                ForEach(partnerships) { p in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(p.player1?.name ?? "Player 1")
                                .font(.appBody(size: 14))
                            Text("0(0)").font(.appCaption(size: 12)).foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack {
                            Text("0(0)") // Placeholder for partnership total
                                .font(.appNumber(size: 16))
                            Text("(\(String(format: "%.1f", p.over ?? 0.0)))")
                                .font(.appNumber(size: 12))
                                .foregroundColor(.gray)
                        }
                        
                        VStack(alignment: .trailing) {
                            Text(p.player2?.name ?? "Player 2")
                                .font(.appBody(size: 14))
                            Text("0(0)").font(.appCaption(size: 12)).foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }
}

// MARK: - Match Info Section
struct MatchInfoSection: View {
    let info: MatchInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("INFO")
                .font(.appHeadline(size: 20))
                .padding(.horizontal)
                .padding(.top)

            VStack(spacing: 0) {
                infoRow(label: "Match", value: info.matchName ?? "N/A")
                infoRow(label: "Series", value: info.series ?? "N/A")
                infoRow(label: "Date", value: formatDate(info.startTime))
                infoRow(label: "Time", value: formatTime(info.startTime))
                infoRow(label: "Toss", value: info.toss ?? "N/A")
                infoRow(label: "Venue", value: info.venue ?? "N/A")
                infoRow(label: "Umpires", value: info.umpires ?? "N/A")
                infoRow(label: "Referee", value: info.referees ?? "N/A")
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }

    private func infoRow(label: String, value: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                Text(label)
                    .foregroundColor(.gray)
                    .frame(width: 100, alignment: .leading)
                
                Text(value)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                if label == "Venue" || label == "Series" {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 12)
            
            Divider()
        }
        .font(.appBody(size: 15))
    }

    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: date)
    }

    private func formatTime(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a 'LOCAL'"
        return formatter.string(from: date)
    }
}
#Preview("Fall of Wickets") {
    FallOfWicketsView(wickets: [
        Wicket(id: UUID(), matchId: UUID(), teamId: UUID(), playerId: UUID(), score: 45, over: 6.2, player: .dummy),
        Wicket(id: UUID(), matchId: UUID(), teamId: UUID(), playerId: UUID(), score: 90, over: 12.4, player: .dummy)
    ])
}

#Preview("Powerplays") {
    PowerplaysView(powerplays: [
        Powerplay(id: UUID(), matchId: UUID(), teamId: UUID(), status: "Mandatory", over: 6.0, runs: 45),
        Powerplay(id: UUID(), matchId: UUID(), teamId: UUID(), status: "Batting", over: 5.0, runs: 40)
    ])
}

#Preview("Partnerships") {
    PartnershipsView(partnerships: [
        Partnership(id: UUID(), matchId: UUID(), teamId: UUID(), player1Id: UUID(), player2Id: UUID(), over: 12.4, player1: .dummy, player2: .dummy)
    ])
}

#Preview("Match Info") {
    MatchInfoSection(info: .dummy)
}
