import SwiftUI

struct MatchScoreHeaderView: View {
    let info: MatchInfo
    
    var body: some View {
        VStack(spacing: 12) {
            Text("India won by 48 runs") // Placeholder for result
                .font(.appBodyBold(size: 15))
                .foregroundColor(.appAccent)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Color.appAccent.opacity(0.1))
            
            HStack {
                Text(info.matchName?.components(separatedBy: " vs ").first ?? "Team 1")
                    .font(.appHeadline(size: 18))
                Spacer()
                Text("238-7 (20 Ov)") // Placeholder
                    .font(.appNumber(size: 18))
            }
            .padding(.horizontal)
            
            Divider()
            
            HStack {
                Text(info.matchName?.components(separatedBy: " vs ").last ?? "Team 2")
                    .font(.appHeadline(size: 18))
                Spacer()
                Text("190-7 (20 Ov)") // Placeholder
                    .font(.appNumber(size: 18))
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
        }
    }
}
