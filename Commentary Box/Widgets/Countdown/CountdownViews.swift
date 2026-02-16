import SwiftUI
import WidgetKit

struct SmallCountdownView: View {
    let data: CountdownMatchData
    let entryDate: Date
    
    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text("NEXT MATCH")
                .font(.custom(WidgetConstants.titleFont, size: 18))
                .foregroundColor(.white)
            
            Spacer()
            
            HStack{
                CountdownTeamLogoView(logoData: data.team1LogoData)
                
                Text("vs")
                    .font(.custom(WidgetConstants.titleFont, size: 12))
                    .foregroundColor(.white)
                
                CountdownTeamLogoView(logoData: data.team2LogoData)
            }
            
            
            Spacer()
            
            HStack{
                Text("in")
                    .font(.custom(WidgetConstants.titleFont, size: 18))
                    .foregroundColor(.white)
                
                Text(data.startTime, style: .timer)
                    .font(.custom(WidgetConstants.valueFont, size: 24))
                    .foregroundColor(.white)
            }
        }
        .widgetStyle()
    }
}

struct CountdownTeamLogoView: View {
    let logoData: Data?
    
    var body: some View {
        Group {
            if let data = logoData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .frame(width: 50, height: 50)
            }
        }
    }
}
