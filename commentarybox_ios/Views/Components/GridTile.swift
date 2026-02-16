import SwiftUI

struct GridTile<Destination: View>: View {
    let title: String
    let asset: String
    let destination: Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 16) {
                Color.randomSVGGradient()
                    .mask(
                        Image(asset)
                            .resizable()
                            .scaledToFit()
                    )
                    .frame(width: 75, height: 75)
                
                Text(title)
                    .font(.appHeadline(size: 18))
                    .foregroundColor(.adaptiveText)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
