struct PlayerCardModalView: View {

    let player: Player
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {

            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            }

            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .frame(width: 100, height: 100)

            Text(player.name)
                .font(.title)
                .fontWeight(.bold)

            Text(player.role)
                .font(.headline)
                .foregroundStyle(.secondary)

            VStack(spacing: 6) {
                Text("Matches: 120")
                Text("Runs: 4500")
                Text("Average: 42.3")
            }
            .font(.subheadline)

            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding()
    }
}
