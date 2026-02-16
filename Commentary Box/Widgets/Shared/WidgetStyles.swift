import SwiftUI
import WidgetKit

struct WidgetConstants {
    static let cornerRadius: CGFloat = 12
    static let padding: CGFloat = 12
    static let headerSpacing: CGFloat = 8
    static let rowSpacing: CGFloat = 6
    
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
                .font(.custom(WidgetConstants.titleFont, size: 18))
                .foregroundColor(.white)
            Spacer()
        }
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
