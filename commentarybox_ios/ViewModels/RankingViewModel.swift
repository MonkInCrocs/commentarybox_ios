import SwiftUI
import Combine

class RankingViewModel: ObservableObject {
    @Published var entityType: RankingEntityType = .teams {
        didSet { Task { await fetchRankings() } }
    }
    @Published var rankingFormat: RankingMatchFormat = .test {
        didSet { Task { await fetchRankings() } }
    }
    @Published var playerType: PlayerRankingType = .batting {
        didSet { Task { await fetchRankings() } }
    }
    
    @Published var teamRankings: [TeamRanking] = []
    @Published var playerRankings: [PlayerRanking] = []
    @Published var isLoading = false
    @Published var activeError: Error?
    
    @MainActor
    func fetchRankings() async {
        isLoading = true
        activeError = nil
        
        do {
            if entityType == .teams {
                teamRankings = try await SupabaseManager.shared.fetchTeamRankings(format: rankingFormat)
            } else {
                playerRankings = try await SupabaseManager.shared.fetchPlayerRankings(format: rankingFormat, category: playerType)
            }
        } catch {
            activeError = AppError.from(error)
            print("Error fetching rankings: \(error)")
        }
        
        isLoading = false
    }
}
