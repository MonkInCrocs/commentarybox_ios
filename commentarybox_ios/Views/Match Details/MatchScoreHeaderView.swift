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
                Text("Team 1") // Should ideally fetch name
                    .font(.appHeadline(size: 18))
                Spacer()
                Text("Score TBD") 
                    .font(.appNumber(size: 18))
            }
            .padding(.horizontal)
            
            Divider()
            
            HStack {
                Text("Team 2") // Should ideally fetch name
                    .font(.appHeadline(size: 18))
                Spacer()
                Text("Score TBD") 
                    .font(.appNumber(size: 18))
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
        }
    }
}
