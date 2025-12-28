enum MatchFormat: String, CaseIterable, Identifiable {
    case t20 = "T20"
    case odi = "ODI"
    case test = "Test"
    case ipl = "IPL"

    var id: String { rawValue }
}

struct MatchFormatSelectorView: View {

    @Binding var selectedFormat: MatchFormat

    var body: some View {
        HStack(spacing: 12) {
            ForEach(MatchFormat.allCases) { format in
                Button {
                    selectedFormat = format
                } label: {
                    Text(format.rawValue)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedFormat == format
                            ? Color.white.opacity(0.15)
                            : Color.white.opacity(0.06)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }
}
