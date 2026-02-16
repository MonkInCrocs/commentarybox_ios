import SwiftUI
import WidgetKit

struct TeamSpotlightMediumView: View {
    let data: TeamSpotlightData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                // Team Logo
                Group {
                    if let logoData = data.logoData, let uiImage = UIImage(data: logoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 140, height: 140)
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 140, height: 140)
                            .overlay(Image(systemName: "flag.fill").foregroundColor(.gray))
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(data.name)
                            .font(.custom(WidgetConstants.titleFont, size: 24))
                            .foregroundColor(.white)
                        
                        if let flagData = data.flagData, let uiImage = UIImage(data: flagData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 16)
                                .cornerRadius(2)
                        }
                    }
                    
                    Text("Cap: \(data.captain)")
                        .font(.custom("Sansation-Regular", size: 14))
                        .foregroundColor(.yellow)
                    
                    Text("Coach: \(data.coach)")
                        .font(.custom("Sansation-Regular", size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer(minLength: 8)
                    
                    VStack(alignment: .center){
                        Text("Ranking")
                            .font(.custom("Sansation-Regular", size: 18))
                            .foregroundColor(.gray)
                        
                        HStack(spacing: 12) {
                            RankItem(rank: data.testRank, label: "TEST")
                            RankItem(rank: data.odiRank, label: "ODI")
                            RankItem(rank: data.t20Rank, label: "T20I")
                        }
                    }
                }
            }
        }
        .widgetStyle()
    }
}

struct RankItem: View {
    let rank: String
    let label: String
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(rank)
                .font(.custom(WidgetConstants.valueFont, size: 18))
                .foregroundColor(.white)
            Text(label)
                .font(.custom("Sansation-Regular", size: 10))
                .foregroundColor(.gray)
        }
    }
}

struct TeamSpotlightLargeView: View {
    let data: TeamSpotlightData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Re-use Medium View layout for the top part (minus containerBackground)
            TeamSpotlightMediumHeader(data: data)
            
            Divider().background(Color.white.opacity(0.2))
            
            // Previous Match
            if let prev = data.previousMatch {
                VStack(alignment: .center, spacing: 4) {
                    Text("PREVIOUS MATCH")
                        .font(.custom(WidgetConstants.titleFont, size: 12))
                        .foregroundColor(.gray)
                    
                    HStack {
                        Text(prev.team1Name)
                        Text("vs")
                        Text(prev.team2Name)
                    }
                    .font(.custom(WidgetConstants.titleFont, size: 16))
                    .foregroundColor(.white)
                    
                    if let result = prev.result {
                        Text(result)
                            .font(.custom("Sansation-Regular", size: 12))
                            .foregroundColor(.yellow)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            
            Divider().background(Color.white.opacity(0.2))
            
            // Upcoming Match
            if let next = data.upcomingMatch {
                VStack(alignment: .center, spacing: 4) {
                    Text("UPCOMING MATCH")
                        .font(.custom(WidgetConstants.titleFont, size: 12))
                        .foregroundColor(.gray)
                    
                    HStack {
                        Text(next.team1Name)
                        Text("vs")
                        Text(next.team2Name)
                    }
                    .font(.custom(WidgetConstants.titleFont, size: 16))
                    .foregroundColor(.white)
                    
                    if let date = next.date {
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                            .font(.custom(WidgetConstants.valueFont, size: 14))
                            .foregroundColor(.white)
                    }
                    
                    if let loc = next.location {
                        Text(loc)
                            .font(.custom("Sansation-Regular", size: 12))
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .widgetStyle()
    }
}

// Helper to share header between Medium and Large
struct TeamSpotlightMediumHeader: View {
    let data: TeamSpotlightData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("TEAM SPOTLIGHT")
                .font(.custom(WidgetConstants.titleFont, size: 18))
                .foregroundColor(.white)
            
            Spacer(minLength: 8)
            
            HStack(alignment: .top, spacing: 12) {
                Group {
                    if let logoData = data.logoData, let uiImage = UIImage(data: logoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 80, height: 80)
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 80, height: 80)
                            .overlay(Image(systemName: "flag.fill").foregroundColor(.gray))
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(data.name)
                            .font(.custom(WidgetConstants.titleFont, size: 24))
                            .foregroundColor(.white)
                        
                        if let flagData = data.flagData, let uiImage = UIImage(data: flagData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 16)
                                .cornerRadius(2)
                        }
                    }
                    
                    Text("Cap: \(data.captain)")
                        .font(.custom("Sansation-Regular", size: 14))
                        .foregroundColor(.yellow)
                    
                    Text("Coach: \(data.coach)")
                        .font(.custom("Sansation-Regular", size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer(minLength: 8)
                    
                    HStack(spacing: 12) {
                        RankItem(rank: data.testRank, label: "TEST")
                        RankItem(rank: data.odiRank, label: "ODI")
                        RankItem(rank: data.t20Rank, label: "T20I")
                    }
                }
            }
        }
    }
}
