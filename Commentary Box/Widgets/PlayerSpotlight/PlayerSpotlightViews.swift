import SwiftUI
import WidgetKit

struct PlayerSpotlightView: View {
    let data: PlayerSpotlightData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                // Left side: Name, Team, Stats
                VStack(alignment: .leading, spacing: 4) {
                    Text(data.name)
                        .font(.custom(WidgetConstants.titleFont, size: 22))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                    
                    HStack(spacing: 6) {
                        Text(data.teamName)
                            .font(.custom(WidgetConstants.titleFont, size: 14))
                            .foregroundColor(.yellow)
                        
                        if let flagData = data.teamFlagData, let uiImage = UIImage(data: flagData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 12)
                                .cornerRadius(2)
                        }
                    }
                    
                    Spacer(minLength: 4)
                    
                    // Stats Grid
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 16) {
                            StatItem(value: data.matches, label: "Mat")
                            StatItem(value: data.wickets, label: "Wkts")
                        }
                        
                        HStack(spacing: 16) {
                            StatItem(value: data.average, label: "Avg")
                            StatItem(value: data.strikeRate, label: "SR")
                        }
                    }
                }
                
                Spacer()
                
                // Right side: Player photo
                if let photoData = data.playerPhotoData, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: .infinity)
                        .offset(x: 10) // Small bleed
                } else {
                    Image(systemName: "person.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 60)
                        .foregroundColor(.gray.opacity(0.3))
                }
            }
        }
        .widgetStyle()
    }
}

struct StatItem: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.custom(WidgetConstants.valueFont, size: 18))
                .foregroundColor(.white)
            Text(label)
                .font(.custom("Sansation-Regular", size: 12))
                .foregroundColor(.gray)
        }
    }
}

struct PlayerSpotlightMediumView: View {
    let data: PlayerSpotlightData
    
    var body: some View {
        PlayerSpotlightView(data: data)
    }
}
