import SwiftUI

struct MatchScoreHeaderView: View {
    let data: DetailedMatchData
    
    var body: some View {
        VStack(spacing: 12) {
            Text(data.status ?? "Live Match") 
                .font(.appBodyBold(size: 15))
                .foregroundColor(.appAccent)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Color.appAccent.opacity(0.1))
            
            HStack {
                Text(data.team1Code ?? data.team1Name ?? "Team 1")
                    .font(.appHeadline(size: 18))
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(data.team1Runs ?? 0)/\(data.team1Wickets ?? 0)") 
                        .font(.appNumber(size: 18))
                    if let overs = data.team1Overs {
                        Text("\(String(format: "%.1f", overs)) ov")
                            .font(.appNumber(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal)
            
            Divider()
            
            HStack {
                Text(data.team2Code ?? data.team2Name ?? "Team 2")
                    .font(.appHeadline(size: 18))
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(data.team2Runs ?? 0)/\(data.team2Wickets ?? 0)") 
                        .font(.appNumber(size: 18))
                    if let overs = data.team2Overs {
                        Text("\(String(format: "%.1f", overs)) ov")
                            .font(.appNumber(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
        }
    }
}
