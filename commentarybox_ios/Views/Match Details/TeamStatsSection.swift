import SwiftUI

struct TeamStatsSection: View {
    let teamName: String
    let teamId: Int
    let data: DetailedMatchData
    
    var body: some View {
        VStack(spacing: 20) {
            // Team Header
            Text(teamName)
                .font(.appTitle(size: 24))
                .padding(.horizontal)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 10)
            
            // Batting Table
            let teamBatting = data.batting.filter { $0.teamId == teamId }
            if !teamBatting.isEmpty {
                BatsmanTableView(batsmen: teamBatting)
            }
            
            // Bowling Table
            let teamBowling = data.bowling.filter { $0.teamId == teamId }
            if !teamBowling.isEmpty {
                BowlerTableView(bowlers: teamBowling)
            }
            
        }
    }
}
