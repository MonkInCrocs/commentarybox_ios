import SwiftUI

// Match Detail Components simplified to only show Match Info and potentially other future components.

// MARK: - Match Info Section
struct MatchInfoSection: View {
    let data: DetailedMatchData

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("INFO")
                .font(.appHeadline(size: 20))
                .padding(.horizontal)
                .padding(.top)

            VStack(spacing: 0) {
                infoRow(label: "Match Type", value: data.matchType ?? "N/A")
                infoRow(label: "Date", value: formatDate(data.startTime))
                infoRow(label: "Time", value: formatTime(data.startTime))
                infoRow(label: "Venue", value: data.venue ?? "N/A")
                infoRow(label: "Status", value: data.status ?? "N/A")
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }

    private func infoRow(label: String, value: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                Text(label)
                    .foregroundColor(.gray)
                    .frame(width: 100, alignment: .leading)
                
                Text(value)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                if label == "Venue" || label == "Series" {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 12)
            
            Divider()
        }
        .font(.appBody(size: 15))
    }

    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: date)
    }

    private func formatTime(_ date: Date?) -> String {
        guard let date = date else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a 'LOCAL'"
        return formatter.string(from: date)
    }
}
#Preview("Match Info") {
    MatchInfoSection(data: .dummy)
}
