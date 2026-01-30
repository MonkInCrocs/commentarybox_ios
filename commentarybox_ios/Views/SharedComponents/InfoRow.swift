import SwiftUI

struct InfoRow: View {
    let title: String
    let value: String
    var showDivider: Bool = true
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .top) {
                Text(title)
                    .font(.appBody(size: 15))
                    .foregroundColor(.secondary)
                    .frame(width: 120, alignment: .leading)
                
                Text(value)
                    .font(.appBodyBold(size: 15))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .padding(.vertical, 4)
            
            if showDivider {
                Divider()
            }
        }
    }
}

#Preview {
    VStack {
        InfoRow(title: "Date", value: "Oct 24, 2024")
        InfoRow(title: "Venue", value: "Melbourne Cricket Ground", showDivider: false)
    }
    .padding()
}
