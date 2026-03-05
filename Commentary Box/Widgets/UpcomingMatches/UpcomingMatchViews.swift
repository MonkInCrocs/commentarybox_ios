import SwiftUI
import WidgetKit

struct UpcomingMatchSmallView: View {
    let match: UpcomingMatch
    
    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text("UPCOMING")
                .font(.custom(WidgetConstants.titleFont, size: 18))
                .foregroundColor(.white)
            Text("MATCH")
                .font(.custom(WidgetConstants.titleFont, size: 18))
                .foregroundColor(.white)
            
            
            HStack {
                WidgetTeamLogoView(data: match.team1LogoData, size: 50)
                
                Text("vs")
                    .font(.custom(WidgetConstants.titleFont, size: 12))
                    .foregroundColor(.white)
                
                WidgetTeamLogoView(data: match.team2LogoData, size: 50)
            }
            
            Spacer()
            
            Text(match.startTime.formatted(date: .abbreviated, time: .omitted).uppercased())
                .font(.custom(WidgetConstants.valueFont, size: 24))
                .foregroundColor(.white)
        }
        .widgetStyle()
    }
}

struct UpcomingMatchLargeView: View {
    let data: UpcomingMatchesData
    
    var body: some View {
        VStack(spacing: 0) {
            WidgetHeader(title: "Upcoming Matches")
                .padding(.bottom, 6)
            
            VStack(spacing: 2) {
                ForEach(data.matches.prefix(3)) { match in
                    LargeMatchRow(
                        team1Name: match.team1Name,
                        team1LogoData: match.team1LogoData,
                        team2Name: match.team2Name,
                        team2LogoData: match.team2LogoData,
                        showDivider: match.id != data.matches.prefix(3).last?.id
                    ) {
                        HStack {
                            Text(match.startTime.formatted(date: .abbreviated, time: .omitted).uppercased())
                                .font(.custom(WidgetConstants.valueFont, size: 14))
                                .foregroundColor(.gray)
                            Spacer()
                            Text(match.venueName)
                                .font(.custom("Sansation-Regular", size: 14))
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
        }
        .widgetStyle()
    }
}

struct UpcomingMatchInlineView: View {
    let match: UpcomingMatch
    
    var body: some View {
        Text("\(match.team1Name) vs \(match.team2Name) on \(match.startTime.formatted(.dateTime.day().month())) ")
            .font(.custom("Sansation-Regular", size: 12))
    }
}

struct UpcomingMatchRectangularView: View {
    let match: UpcomingMatch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(match.team1Name) vs \(match.team2Name)")
                .font(.custom(WidgetConstants.titleFont, size: 18))
            HStack{
                Text("on")
                    .font(.custom(WidgetConstants.titleFont, size: 18))
            Text(match.startTime.formatted(date: .abbreviated, time: .omitted).uppercased())
                .font(.custom(WidgetConstants.valueFont, size: 18))
                .foregroundColor(.secondary)
            }
        }
    }
}
