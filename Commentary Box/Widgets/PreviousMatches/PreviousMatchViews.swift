import SwiftUI
import WidgetKit

struct PreviousMatchSmallView: View {
    let match: PreviousWidgetMatch
    
    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text("PREVIOUS")
                .font(.custom(WidgetConstants.titleFont, size: 18))
                .foregroundColor(.white)
            
            Text("MATCH")
                .font(.custom(WidgetConstants.titleFont, size: 18))
                .foregroundColor(.white)
            
            Spacer()
            
            HStack {
                WidgetTeamLogoView(data: match.team1LogoData, size: 50)
                
                Text("vs")
                    .font(.custom(WidgetConstants.titleFont, size: 12))
                    .foregroundColor(.white)
                
                WidgetTeamLogoView(data: match.team2LogoData, size: 50)
            }
            
            Spacer()
            
            Text(match.resultString.uppercased())
                .font(.custom(WidgetConstants.valueFont, size: 18))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .widgetStyle()
    }
}

struct PreviousMatchLargeView: View {
    let data: PreviousMatchesWidgetData
    
    var body: some View {
        VStack(spacing: 0) {
            WidgetHeader(title: "Previous Matches")
                .padding(.bottom, 6)

            
            VStack(spacing: 2) {
                ForEach(data.matches.prefix(3)) { match in
                    LargeMatchRow(
                        team1Name: match.team1Name,
                        team1LogoData: match.team1LogoData,
                        team1Score: match.team1Score,
                        team2Name: match.team2Name,
                        team2LogoData: match.team2LogoData,
                        team2Score: match.team2Score,
                        showDivider: match.id != data.matches.prefix(3).last?.id
                    ) {
                        HStack {
                            Spacer()
                            Text(match.resultString)
                                .font(.custom(WidgetConstants.titleFont, size: 14))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                            Spacer()
                        }
                    }
                }
            }
        }
        .widgetStyle()
    }
}
