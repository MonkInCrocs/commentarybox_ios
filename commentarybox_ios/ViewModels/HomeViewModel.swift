import SwiftUI
import Combine

class HomeViewModel: ObservableObject {
    @Published var liveMatches: [DBLiveMatch] = []
    @Published var upcomingMatches: [DBUpcomingMatch] = []
    @Published var isLoading = false
    @Published var activeError: Error?
    
    private var liveMatchObservationTask: Task<Void, Never>?
    private var upcomingMatchObservationTask: Task<Void, Never>?
    
    @MainActor
    func fetchHomeData() async {
        isLoading = true
        activeError = nil
        
        // Start real-time observations
        startObservations()
        
        isLoading = false
    }
    
    @MainActor
    private func startObservations() {
        // Cancel existing tasks if any
        stopObservations()
        
        liveMatchObservationTask = Task {
            do {
                for try await matches in SupabaseManager.shared.observeLiveMatches() {
                    await MainActor.run {
                        self.liveMatches = matches
                    }
                }
            } catch {
                await MainActor.run {
                    self.activeError = error
                }
            }
        }
        
        upcomingMatchObservationTask = Task {
            do {
                for try await matches in SupabaseManager.shared.observeUpcomingMatches() {
                    await MainActor.run {
                        self.upcomingMatches = matches
                    }
                }
            } catch {
                await MainActor.run {
                    self.activeError = error
                }
            }
        }
    }
    
    func stopObservations() {
        liveMatchObservationTask?.cancel()
        upcomingMatchObservationTask?.cancel()
        liveMatchObservationTask = nil
        upcomingMatchObservationTask = nil
    }
    
    deinit {
        liveMatchObservationTask?.cancel()
        upcomingMatchObservationTask?.cancel()
    }
}
