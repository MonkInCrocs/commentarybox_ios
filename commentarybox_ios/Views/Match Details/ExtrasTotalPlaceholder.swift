import SwiftUI

struct ExtrasTotalPlaceholder: View {
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Extras").fontWeight(.bold)
                Spacer()
                Text("2 (b 0, lb 0, w 2, nb 0, p 0)").font(.caption)
            }
            Divider()
            HStack {
                Text("Total").fontWeight(.bold)
                Spacer()
                Text("190-7 (20 Overs, RR: 9.5)").font(.caption)
            }
        }
        .padding()
        .font(.subheadline)
        .background(.ultraThinMaterial)
        .padding(.horizontal)
    }
}
