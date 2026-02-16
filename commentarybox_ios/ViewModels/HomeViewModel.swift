import SwiftUI
import Combine

class HomeViewModel: ObservableObject {
    @Published var liveMatches: [DBLiveMatch] = []
    @Published var upcomingMatches: [DBUpcomingMatch] = []
    @Published var isLoading = false
    @Published var activeError: Error?
    
    @MainActor
    func fetchHomeData() async {
        isLoading = true
        activeError = nil
        do {
            // using async let to fetch in parallel
            async let live = SupabaseManager.shared.fetchLiveMatches()
            async let upcoming = SupabaseManager.shared.fetchUpcomingMatches()
            
            let (fetchedLive, fetchedUpcoming) = try await (live, upcoming)
            
            self.liveMatches = fetchedLive
            self.upcomingMatches = fetchedUpcoming
        } catch {
            self.activeError = AppError.from(error)
            print("Error fetching home data: \(error)")
        }
        isLoading = false
    }
}
