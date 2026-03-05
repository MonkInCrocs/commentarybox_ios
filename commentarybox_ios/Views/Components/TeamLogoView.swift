import SwiftUI

struct TeamLogoView: View {
    let logoUrl: String?
    let altLogoUrl: String?
    let systemImage: String
    let size: CGFloat
    
    init(logoUrl: String?, altLogoUrl: String? = nil, systemImage: String, size: CGFloat) {
        self.logoUrl = logoUrl
        self.altLogoUrl = altLogoUrl
        self.systemImage = systemImage
        self.size = size
    }
    
    var body: some View {
        let finalUrl = (logoUrl != nil && !logoUrl!.isEmpty) ? logoUrl : altLogoUrl
        
        Group {
            if let logoString = finalUrl, let url = URL(string: logoString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: size, height: size)
                    case .success(let image):
                        image.resizable()
                             .aspectRatio(contentMode: .fit)
                             .frame(width: size, height: size)
                    case .failure:
                        Image(systemName: systemImage)
                            .font(.system(size: size * 0.8))
                            .foregroundColor(.appAccent)
                            .frame(width: size, height: size)
                    @unknown default:
                        EmptyView()
                    }
                }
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
