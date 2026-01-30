import SwiftUI

struct BatsmanTableView: View {
    let batsmen: [BattingStat]

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            
            ForEach(batsmen) { batsman in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        NavigationLink {
                            if let player = batsman.player {
                                PlayerDetailFullView(player: player)
                            }
                        } label: {
                            Text(batsman.player?.name ?? "Unknown")
                                .font(.appBodyBold(size: 15))
                                .foregroundColor(.appAccent)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 0) {
                            statItem("\(batsman.runs ?? 0)", width: 30, weight: .bold)
                            statItem("\(batsman.balls ?? 0)", width: 30)
                            statItem("\(batsman.fours ?? 0)", width: 30)
                            statItem("\(batsman.sixes ?? 0)", width: 30)
                            statItem(String(format: "%.2f", batsman.strikeRate ?? 0.0), width: 50)
                        }
                    }
                    
                    Text(batsman.status ?? "not out")
                        .font(.appCaption(size: 12))
                        .foregroundColor(.gray)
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
        HStack {
            Text("Batter").frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 0) {
                Text("R").frame(width: 30)
                Text("B").frame(width: 30)
                Text("4s").frame(width: 30)
                Text("6s").frame(width: 30)
                Text("SR").frame(width: 50)
            }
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
    BatsmanTableView(batsmen: [
        BattingStat(id: UUID(), matchId: UUID(), teamId: UUID(), playerId: UUID(), status: "c Smith b Hazlewood", runs: 49, balls: 40, fours: 3, sixes: 3, strikeRate: 122.5, player: .dummy),
        BattingStat(id: UUID(), matchId: UUID(), teamId: UUID(), playerId: UUID(), status: "not out", runs: 89, balls: 90, fours: 10, sixes: 3, strikeRate: 98.89, player: .dummy)
    ])
}
