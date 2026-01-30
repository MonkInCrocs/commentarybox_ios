import SwiftUI
import Supabase

struct FavouriteView: View {
    @State private var selectedTab = "Player"
    let tabs = ["Player", "Team", "IPL"]

    var body: some View {
        VStack(spacing: 0) {
            Picker("Favorites", selection: $selectedTab) {
                ForEach(tabs, id: \.self) { tab in
                    Text(tab).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            FavoriteDetailView(type: selectedTab)
        }
        .navigationTitle("Favorites")
    }
}


#Preview {
    NavigationStack {
        FavouriteView()
    }
}
