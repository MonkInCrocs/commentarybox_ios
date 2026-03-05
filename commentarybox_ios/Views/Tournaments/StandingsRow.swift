import SwiftUI

struct StandingsRow: View {
    let standing: LeagueStanding
    
    var body: some View {
        HStack(spacing: 0) {
            // Position
            Text("\(standing.position)")
                .font(.appBody(size: 14))
                .frame(width: 30, alignment: .leading)
            
            // Team
            HStack(spacing: 8) {
                TeamLogoView(logoUrl: standing.team?.teamFlag, altLogoUrl: standing.team?.altImagePath, systemImage: "flag.fill", size: 24)
                Text(standing.team?.teamCode ?? standing.team?.name ?? "UNK")
                    .font(.appBodyBold(size: 14))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Stats
            Group {
                Text("\(standing.played)")
                    .frame(width: 30)
                Text("\(standing.won)")
                    .frame(width: 30)
                Text("\(standing.lost)")
                    .frame(width: 30)
                Text("\(standing.points)")
                    .font(.appBodyBold(size: 14))
                    .frame(width: 40)
                Text(String(format: "%.3f", standing.nettoRunRate))
                    .frame(width: 60, alignment: .trailing)
            }
            .font(.appBody(size: 13))
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
    }
}
