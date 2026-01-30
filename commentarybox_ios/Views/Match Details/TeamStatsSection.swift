import SwiftUI

struct TeamStatsSection: View {
    let teamName: String
    let teamId: UUID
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
            
            // Fall of Wickets (where team_id is the batting team)
            let teamWickets = data.wickets.filter { $0.teamId == teamId }
            if !teamWickets.isEmpty {
                FallOfWicketsView(wickets: teamWickets)
            }
            
            // Powerplay (batting team)
            let teamPowerplays = data.powerplays.filter { $0.teamId == teamId }
            if !teamPowerplays.isEmpty {
                PowerplaysView(powerplays: teamPowerplays)
            }
            
            // Partnerships (batting team)
            let teamPartnerships = data.partnerships.filter { $0.teamId == teamId }
            if !teamPartnerships.isEmpty {
                PartnershipsView(partnerships: teamPartnerships)
            }
        }
    }
}
