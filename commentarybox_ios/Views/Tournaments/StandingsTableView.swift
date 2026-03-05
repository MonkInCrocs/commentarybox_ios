import SwiftUI

struct StandingsTableView: View {
    let standings: [LeagueStanding]
    
    var body: some View {
        VStack(spacing: 0) {
            headerRow
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .background(Color.secondary.opacity(0.1))
            
            ForEach(standings) { standing in
                StandingsRow(standing: standing)
                if standing.id != standings.last?.id {
                    Divider()
                        .padding(.horizontal, 8)
                }
            }
        }
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var headerRow: some View {
        HStack(spacing: 0) {
            Text("#")
                .frame(width: 30, alignment: .leading)
            Text("TEAM")
                .frame(maxWidth: .infinity, alignment: .leading)
            Group {
                Text("P")
                    .frame(width: 30)
                Text("W")
                    .frame(width: 30)
                Text("L")
                    .frame(width: 30)
                Text("PTS")
                    .frame(width: 40)
                Text("NRR")
                    .frame(width: 60, alignment: .trailing)
            }
        }
        .font(.appBodyBold(size: 12))
        .foregroundStyle(.secondary)
    }
}
