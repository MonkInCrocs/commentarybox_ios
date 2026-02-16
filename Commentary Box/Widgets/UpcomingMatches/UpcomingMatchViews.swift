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
                TeamLogoView(data: match.team1LogoData, size: 50)
                
                Text("vs")
                    .font(.custom(WidgetConstants.titleFont, size: 12))
                    .foregroundColor(.white)
                
                TeamLogoView(data: match.team2LogoData, size: 50)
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
            
            VStack(spacing: 4) {
                ForEach(data.matches.prefix(3)) { match in
                    VStack(spacing: 4) {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading) {
                                TeamLogoView(data: match.team1LogoData, size: 50)
                                Text(match.team1Name)
                                    .font(.custom(WidgetConstants.titleFont, size: 18))
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                TeamLogoView(data: match.team2LogoData, size: 50)
                                Text(match.team2Name)
                                    .font(.custom(WidgetConstants.titleFont, size: 18))
                            }
                        }
                        
                        HStack {
                            Text(match.startTime.formatted(date: .abbreviated, time: .omitted).uppercased())
                                .font(.custom(WidgetConstants.valueFont, size: 14))
                                .foregroundColor(.gray)
                            Spacer()
                            Text(match.venueName)
                                .font(.custom("Sansation-Regular", size: 14))
                                .foregroundColor(.gray)
                        }
                        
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

// Minimal TeamLogoView for widget if not already available or shared
struct TeamLogoView: View {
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
