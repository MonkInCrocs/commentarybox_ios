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
                PreviousTeamLogoView(data: match.team1LogoData, size: 50)
                
                Text("vs")
                    .font(.custom(WidgetConstants.titleFont, size: 12))
                    .foregroundColor(.white)
                
                PreviousTeamLogoView(data: match.team2LogoData, size: 50)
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
                .padding(.bottom, 12)

            
            VStack(spacing: 10) {
                ForEach(data.matches.prefix(3)) { match in
                    VStack(spacing: 4) {
                        HStack(alignment: .top) {
                            // Team 1
                            VStack(alignment: .leading, spacing: 2) {
                                PreviousTeamLogoView(data: match.team1LogoData, size: 30)
                                Text(match.team1Name)
                                    .font(.custom(WidgetConstants.titleFont, size: 13))
                                    .foregroundColor(.white)
                                Text(match.team1Score)
                                    .font(.custom(WidgetConstants.valueFont, size: 12))
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                            
                            // Team 2
                            VStack(alignment: .trailing, spacing: 2) {
                                PreviousTeamLogoView(data: match.team2LogoData, size: 30)
                                Text(match.team2Name)
                                    .font(.custom(WidgetConstants.titleFont, size: 13))
                                    .foregroundColor(.white)
                                Text(match.team2Score)
                                    .font(.custom(WidgetConstants.valueFont, size: 12))
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        Text(match.resultString)
                            .font(.custom(WidgetConstants.titleFont, size: 14))
                            .foregroundColor(.white)
                        
                        if match.id != data.matches.prefix(3).last?.id {
                            Divider()
                                .background(Color.white.opacity(0.3))
                                .padding(.top, 4)
                        }
                    }
                }
            }
        }
        .widgetStyle()
    }
}

struct PreviousTeamLogoView: View {
    let data: Data?
    let size: CGFloat
    
    var body: some View {
        Group {
            if let data = data, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: size / 4))
            } else {
                RoundedRectangle(cornerRadius: size / 4)
                    .fill(Color.white)
                    .frame(width: size, height: size)
            }
        }
    }
}
