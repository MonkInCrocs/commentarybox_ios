import SwiftUI

struct BowlerTableView: View {
    let bowlers: [BowlingStat]

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            
            ForEach(bowlers) { bowler in
                HStack(spacing: 0) {
                    NavigationLink {
                        if let player = bowler.player {
                            PlayerDetailFullView(player: player)
                        }
                    } label: {
                        Text(bowler.player?.name ?? "Unknown")
                            .font(.appBodyBold(size: 15))
                            .foregroundColor(.appAccent)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    statItem(String(format: "%.1f", bowler.overs ?? 0.0), width: 30)
                    statItem("\(bowler.maidens ?? 0)", width: 25)
                    statItem("\(bowler.runs ?? 0)", width: 30)
                    statItem("\(bowler.wickets ?? 0)", width: 25, weight: .bold)
                    statItem("\(bowler.nb ?? 0)", width: 25)
                    statItem("\(bowler.wd ?? 0)", width: 25)
                    statItem(String(format: "%.2f", bowler.eco ?? 0.0), width: 40)
                }
                .padding(.vertical, 8)
                Divider()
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

    private var header: some View {
        HStack(spacing: 0) {
            Text("Bowler").frame(maxWidth: .infinity, alignment: .leading)
            Text("O").frame(width: 30)
            Text("M").frame(width: 25)
            Text("R").frame(width: 30)
            Text("W").frame(width: 25)
            Text("NB").frame(width: 25)
            Text("WD").frame(width: 25)
            Text("ECO").frame(width: 40)
        }
        .font(.appCaption(size: 12))
        .foregroundColor(.gray)
        .padding(.bottom, 8)
    }

    private func statItem(_ text: String, width: CGFloat, weight: Font.Weight = .regular) -> some View {
        Text(text)
            .font(.appNumber(size: 13))
            .fontWeight(weight)
            .frame(width: width, alignment: .trailing)
    }
}
#Preview {
    BowlerTableView(bowlers: [
        BowlingStat(id: UUID(), matchId: UUID(), teamId: UUID(), playerId: UUID(), overs: 10.0, maidens: 1, runs: 45, wickets: 2, nb: 0, wd: 2, eco: 4.5, player: .dummy),
        BowlingStat(id: UUID(), matchId: UUID(), teamId: UUID(), playerId: UUID(), overs: 8.0, maidens: 0, runs: 50, wickets: 1, nb: 1, wd: 3, eco: 6.25, player: .dummy)
    ])
}
