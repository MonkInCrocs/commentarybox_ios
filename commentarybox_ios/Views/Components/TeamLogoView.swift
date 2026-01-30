import SwiftUI

struct TeamLogoView: View {
    let logoUrl: String?
    let systemImage: String
    let size: CGFloat
    
    var body: some View {
        Group {
            if let logoUrl = logoUrl, let url = URL(string: logoUrl) {
                AsyncImage(url: url) { image in
                    image.resizable()
                         .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView()
                }
                .frame(width: size, height: size)
            } else {
                Image(systemName: systemImage)
                    .font(.system(size: size * 0.8))
                    .foregroundColor(.appAccent)
                    .frame(width: size, height: size)
            }
        }
    }
}

#Preview {
    HStack {
        TeamLogoView(logoUrl: nil, systemImage: "flag.fill", size: 50)
        TeamLogoView(logoUrl: "https://drive.google.com/uc?export=view&id=1RF9nB4vnAQt7kFaS74j8SUkdNiEYDKzo", systemImage: "flag.fill", size: 50)
    }
}
