import SwiftUI
import Combine

class MatchDetailsViewModel: ObservableObject {
    @Published var matchData: DetailedMatchData?
    @Published var isLoading = true
    @Published var activeError: Error?
    
    private var detailedObservationTask: Task<Void, Never>?
    
    @MainActor
    func fetchMatchDetails(matchId: Int, isLive: Bool) async {
        isLoading = true
        activeError = nil
        
        // Start real-time observation
        detailedObservationTask?.cancel()
        detailedObservationTask = Task {
            for await data in SupabaseManager.shared.observeDetailedMatchData(matchId: matchId, isLive: isLive) {
                self.matchData = data
                self.isLoading = false
            }
        }
    }
    
    func stopObservation() {
        detailedObservationTask?.cancel()
        detailedObservationTask = nil
    }
    
    deinit {
        detailedObservationTask?.cancel()
    }
}
