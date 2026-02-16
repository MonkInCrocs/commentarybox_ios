import SwiftUI
import Combine

class InsightsViewModel: ObservableObject {
    @Published var facts: [Fact] = []
    @Published var rules: [Rule] = []
    @Published var venues: [Venue] = []
    @Published var categories: [String] = []
    @Published var categoryData: [String: (score: Int, total: Int)] = [:]
    @Published var leaderboard: [LeaderboardEntry] = []
    
    @Published var isLoading = false
    @Published var activeError: Error?
    
    @MainActor
    func fetchFacts() async {
        isLoading = true
        activeError = nil
        do {
            let fetchedFacts = try await SupabaseManager.shared.fetchFacts()
            self.facts = fetchedFacts.shuffled()
        } catch {
            activeError = AppError.from(error)
            print("Error loading facts: \(error)")
        }
        isLoading = false
    }
    
    @MainActor
    func fetchRules() async {
        isLoading = true
        activeError = nil
        do {
            self.rules = try await SupabaseManager.shared.fetchRules()
        } catch {
            activeError = AppError.from(error)
            print("Error loading rules: \(error)")
        }
        isLoading = false
    }
    
    @MainActor
    func fetchVenues() async {
        isLoading = true
        activeError = nil
        do {
            self.venues = try await SupabaseManager.shared.fetchVenues()
        } catch {
            activeError = AppError.from(error)
            print("Error loading venues: \(error)")
        }
        isLoading = false
    }
    
    @MainActor
    func fetchChallengesData() async {
        isLoading = true
        activeError = nil
        
        do {
            // Fetch categories
            self.categories = try await SupabaseManager.shared.fetchChallengeCategories()
            
            // Fetch scores and totals for each category
            // Note: This could be optimized to fetch in parallel or batch if SupabaseManager supports it
            var newData: [String: (score: Int, total: Int)] = [:]
            for category in self.categories {
                async let score = SupabaseManager.shared.fetchUserScore(category: category)
                async let questions = SupabaseManager.shared.fetchMiniChallenges(category: category)
                let (s, q) = try await (score, questions)
                newData[category] = (score: s, total: q.count)
            }
            self.categoryData = newData
            
            // Fetch global leaderboard
            self.leaderboard = try await SupabaseManager.shared.fetchGlobalLeaderboard(limit: 5)
        } catch {
            activeError = AppError.from(error)
            print("Error loading challenges: \(error)")
        }
        
        isLoading = false
    }
}
