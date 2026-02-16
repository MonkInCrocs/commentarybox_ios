import SwiftUI

struct TeamsSelectionView: View {
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                GridTile(title: "National", asset: "Natonal Teams", destination: TeamListView(teamType: "national"))
                GridTile(title: "IPL", asset: "IPL", destination: TeamListView(teamType: "ipl"))
            }
            .padding()
        }
        .navigationTitle("Teams")
        .background(Color.adaptiveBackground.ignoresSafeArea())
    }
}



#Preview {
    NavigationView {
        TeamsSelectionView()
    }
}
