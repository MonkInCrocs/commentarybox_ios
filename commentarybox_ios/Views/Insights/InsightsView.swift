import SwiftUI

struct InsightsView: View {
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                GridTile(title: "Rules", asset: "Rules", destination: RulesView())
                GridTile(title: "Facts", asset: "Fast Facts", destination: FactsView())
                GridTile(title: "Venues", asset: "Stadium", destination: VenuesView())
            }
            .padding()
        }
        .navigationTitle("Insights")
        .background(Color.black.ignoresSafeArea())
    }
}



