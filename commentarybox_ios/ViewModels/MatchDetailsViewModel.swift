import SwiftUI
import Combine

class MatchDetailsViewModel: ObservableObject {
    @Published var matchData: DetailedMatchData?
    @Published var isLoading = true
    @Published var activeError: Error?
    
    @MainActor
    func fetchMatchDetails(matchId: Int, isLive: Bool) async {
        isLoading = true
        activeError = nil
        do {
            matchData = try await SupabaseManager.shared.fetchDetailedMatchData(matchId: matchId, isLive: isLive)
        } catch {
            activeError = AppError.from(error)
            print("Error fetching match details: \(error)")
        }
        isLoading = false
    }
}
