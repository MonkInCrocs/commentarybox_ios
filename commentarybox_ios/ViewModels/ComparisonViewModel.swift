import SwiftUI
import Combine

class ComparisonViewModel: ObservableObject {
    @Published var player1: Player? {
        didSet {
            Task { await fetchStats() }
        }
    }
    @Published var player2: Player? {
        didSet {
            Task { await fetchStats() }
        }
    }
    
    @Published var career1: PlayerCareer?
    @Published var career2: PlayerCareer?
    @Published var isLoadingStats = false
    
    @MainActor
    func fetchStats() async {
        guard let p1 = player1, let p2 = player2 else { return }
        
        // Only show loading if we are actually fetching for new players
        isLoadingStats = true
        career1 = nil
        career2 = nil
        
        // Construct career data from Player object since player_career table might not exist or be populated
        self.career1 = createCareerFromPlayer(p1)
        self.career2 = createCareerFromPlayer(p2)
        
        isLoadingStats = false
    }
    
    private func createCareerFromPlayer(_ player: Player) -> PlayerCareer {
        return PlayerCareer(
            id: UUID(),
            playerId: player.id,
            type: "Overall",
            matches: player.matchesPlayed ?? 0,
            innings: 0,
            runsScored: 0, // Not available in Player struct
            notOuts: 0,
            highestInningScore: 0,
            strikeRate: player.strikeRate ?? 0.0,
            ballsFaced: 0,
            average: player.average ?? 0.0,
            fourX: 0,
            sixX: 0,
            fifties: 0,
            hundreds: 0,
            wickets: player.wickets ?? 0,
            runsConceded: 0,
            economy: 0.0,
            overs: 0.0,
            updatedAt: Date()
        )
    }
}
