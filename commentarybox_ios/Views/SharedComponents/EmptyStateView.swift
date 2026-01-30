import SwiftUI

struct EmptyStateView: View {
    var title: String
    var systemImage: String
    var description: String?
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 50))
                .foregroundColor(.secondary.opacity(0.5))
            
            Text(title)
                .font(.appHeadline(size: 18))
                .foregroundColor(.secondary)
            
            if let description = description {
                Text(description)
                    .font(.appBody(size: 15))
                    .foregroundColor(.secondary.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    EmptyStateView(title: "No Data", systemImage: "tray")
}
