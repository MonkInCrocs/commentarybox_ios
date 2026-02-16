import SwiftUI

/// A component to handle empty states and edge cases elegantly across the app
struct EmptyStateView: View {
    let title: String
    let message: String
    let icon: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundStyle(Color.appAccent.opacity(0.4))
                .padding(.bottom, 8)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.appHeadline(size: 20))
                
                Text(message)
                    .font(.appBody(size: 15))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.appBodyBold(size: 16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(Color.appAccent)
                        .clipShape(Capsule())
                        .shadow(color: .appAccent.opacity(0.2), radius: 8, y: 4)
                }
                .padding(.top, 12)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

/// Helper for edge case data scenarios
enum EdgeCase {
    case noResults(String)
    case missingData(String)
    case connectionLost
    
    @ViewBuilder
    var view: some View {
        switch self {
        case .noResults(let query):
            EmptyStateView(
                title: "No Matches Found",
                message: "We couldn't find any results for '\(query)'. Try a different search.",
                icon: "magnifyingglass"
            )
        case .missingData(let entity):
            EmptyStateView(
                title: "Missing \(entity)",
                message: "This \(entity.lowercased()) information isn't available yet. Check back later!",
                icon: "square.dashed"
            )
        case .connectionLost:
            EmptyStateView(
                title: "Signal Lost",
                message: "Your connection was interrupted. Please check your internet.",
                icon: "wifi.slash"
            )
        }
    }
}

#Preview {
    EmptyStateView(
        title: "No Data Available",
        message: "There is nothing to show here yet.",
        icon: "tray"
    )
}
