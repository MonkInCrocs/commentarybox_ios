import SwiftUI
import Combine

class MatchDetailsViewModel: ObservableObject {
    @Published var matchData: DetailedMatchData?
    @Published var isLoading = true
    @Published var errorMessage: String?
    
    @MainActor
    func fetchMatchDetails(matchId: UUID, isLive: Bool) async {
        isLoading = true
        errorMessage = nil
        do {
            matchData = try await SupabaseManager.shared.fetchDetailedMatchData(matchId: matchId, isLive: isLive)
        } catch {
            errorMessage = error.localizedDescription
            print("Error fetching match details: \(error)")
        }
        isLoading = false
    }
}
