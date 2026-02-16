
import SwiftUI

struct NetworkImage: View {
    let url: URL
    @State private var image: UIImage? = nil
    @State private var errorMsg: String? = nil
    
    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if let errorMsg = errorMsg {
                Color.red
                    .overlay(
                        Text(errorMsg)
                            .font(.system(size: 6))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                    )
            } else {
                Color.purple // DEBUG: Purple = New Code Loading...
            }
        }
        .task {
            do {
                var request = URLRequest(url: url)
                request.timeoutInterval = 5
                // Add a Safari-like User-Agent to avoid CDN blocking
                request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
                request.cachePolicy = .returnCacheDataElseLoad
                
                let (data, response) = try await URLSession.shared.data(for: request)
                
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                    self.errorMsg = "HTTP \(httpResponse.statusCode)"
                } else if let uiImage = UIImage(data: data) {
                    self.image = uiImage
                } else {
                    self.errorMsg = "Bad Data"
                }
            } catch {
                self.errorMsg = error.localizedDescription
            }
        }
    }
}
