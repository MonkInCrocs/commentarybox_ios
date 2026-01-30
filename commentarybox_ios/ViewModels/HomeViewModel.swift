import SwiftUI
import Combine

class HomeViewModel: ObservableObject {
    @Published var liveMatches: [(MatchInfo, DBLiveMatch)] = []
    @Published var upcomingMatches: [(MatchInfo, DBUpcomingMatch)] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @MainActor
    func fetchHomeData() async {
        isLoading = true
        errorMessage = nil
        do {
            // using async let to fetch in parallel
            async let live = SupabaseManager.shared.fetchLiveMatches()
            async let upcoming = SupabaseManager.shared.fetchUpcomingMatches()
            
            let (fetchedLive, fetchedUpcoming) = try await (live, upcoming)
            
            self.liveMatches = fetchedLive
            self.upcomingMatches = fetchedUpcoming
        } catch {
            self.errorMessage = "Error fetching home data: \(error.localizedDescription)"
            print("Error fetching home data: \(error)")
        }
        isLoading = false
    }
}
