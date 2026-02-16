import SwiftUI
import WidgetKit

struct ICCRankingWidgetView: View {
    var entry: ICCRankingEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: WidgetConstants.headerSpacing) {
            WidgetHeader(title: entry.title)
            
            VStack(spacing: WidgetConstants.rowSpacing) {
                ForEach(entry.rankings.prefix(3), id: \.rank) { item in
                    RankingRow(item: item)
                }
            }
            
            Spacer(minLength: 0)
        }
        .widgetStyle()
    }
}

struct RankingRow: View {
    let item: RankingEntry
    
    var body: some View {
        HStack(spacing: 8) {
            Text("\(item.rank)")
                .font(.custom(WidgetConstants.valueFont, size: 16))
                .foregroundColor(.gray)
                .frame(width: 15)
            
            if let data = item.logoData, let uiImage = UIImage(data: data) {
                if item.isPlayer {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .clipShape(Circle())
                } else {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            } else {
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 24, height: 24)
                    .overlay(
                        Image(systemName: item.isPlayer ? "person.fill" : "flag.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.gray)
                    )
            }
            
            Text(item.name)
                .font(.custom(WidgetConstants.titleFont, size: 14))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Spacer()
            
            if let rating = item.rating {
                Text(rating)
                    .font(.custom(WidgetConstants.valueFont, size: 14))
                    .foregroundColor(.yellow)
            }
        }
        .widgetRowStyle()
    }
}
