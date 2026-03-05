import SwiftUI
import WidgetKit

struct WidgetConstants {
    static let cornerRadius: CGFloat = 12
    static let padding: CGFloat = 10
    static let headerSpacing: CGFloat = 8
    static let rowSpacing: CGFloat = 4
    
    static let titleFont = "Sansation-Bold"
    static let valueFont = "RacingSansOne-Regular"
}

struct WidgetBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(WidgetConstants.padding)
            .containerBackground(.black.opacity(0.85), for: .widget)
    }
}

extension View {
    func widgetStyle() -> some View {
        self.modifier(WidgetBackground())
    }
}

struct WidgetHeader: View {
    let title: String
    
    var body: some View {
        HStack {
            Spacer()
            Text(title.uppercased())
                .font(.custom(WidgetConstants.titleFont, size: 16))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.top, 2)
    }
}

struct WidgetRowBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

extension View {
    func widgetRowStyle() -> some View {
        self.modifier(WidgetRowBackground())
    }
}

struct WidgetTeamLogoView: View {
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
                    .fill(Color.white.opacity(0.1))
                    .frame(width: size, height: size)
                    .overlay(
                        Image(systemName: "hand.point.up.left.fill")
                            .font(.system(size: size * 0.5))
                            .foregroundColor(.white.opacity(0.2))
                    )
            }
        }
    }
}

struct WidgetTeamView: View {
    let name: String
    let logoData: Data?
    let score: String?
    let alignment: HorizontalAlignment
    let logoSize: CGFloat = 40
    
    var body: some View {
        VStack(alignment: alignment, spacing: 2) {
            WidgetTeamLogoView(data: logoData, size: logoSize)
            Text(name)
                .font(.custom(WidgetConstants.titleFont, size: 14))
                .foregroundColor(.white)
            if let score = score {
                Text(score)
                    .font(.custom(WidgetConstants.valueFont, size: 12))
                    .foregroundColor(.gray)
            }
        }
    }
}

struct LargeMatchRow<BottomContent: View>: View {
    let team1Name: String
    let team1LogoData: Data?
    let team1Score: String?
    let team2Name: String
    let team2LogoData: Data?
    let team2Score: String?
    let bottomContent: BottomContent
    let showDivider: Bool
    
    init(
        team1Name: String,
        team1LogoData: Data?,
        team1Score: String? = nil,
        team2Name: String,
        team2LogoData: Data?,
        team2Score: String? = nil,
        showDivider: Bool = true,
        @ViewBuilder bottomContent: () -> BottomContent
    ) {
        self.team1Name = team1Name
        self.team1LogoData = team1LogoData
        self.team1Score = team1Score
        self.team2Name = team2Name
        self.team2LogoData = team2LogoData
        self.team2Score = team2Score
        self.showDivider = showDivider
        self.bottomContent = bottomContent()
    }
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(alignment: .top) {
                WidgetTeamView(name: team1Name, logoData: team1LogoData, score: team1Score, alignment: .leading)
                Spacer()
                WidgetTeamView(name: team2Name, logoData: team2LogoData, score: team2Score, alignment: .trailing)
            }
            
            bottomContent
            
            if showDivider {
                Divider()
                    .background(Color.white.opacity(0.2))
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 2)
    }
}
