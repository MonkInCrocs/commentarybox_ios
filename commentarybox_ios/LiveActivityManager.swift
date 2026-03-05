
import Foundation
import ActivityKit
import Supabase
import Combine
import UIKit

@MainActor
class LiveActivityManager: ObservableObject {
    static let shared = LiveActivityManager()
    
    @Published var isActivityEnabled: Bool = UserDefaults.standard.bool(forKey: "isLiveActivityEnabled") {
        didSet {
            UserDefaults.standard.set(isActivityEnabled, forKey: "isLiveActivityEnabled")
        }
    }
    
    @Published var selectedLeagueId: String? = nil
    
    private var lastSavedToken: String?
    private var pushToStartTokenTask: Task<Void, Never>?
    private var subscriptionCancellable: AnyCancellable?
    
    private init() {
        // If enabled in settings, start observing immediately on app launch
        if isActivityEnabled {
            observePushToStartToken()
        }
        
        // Fetch initial league selection
        Task {
            await fetchInitialState()
        }
        
        setupSubscriptionObserver()
    }
    
    private func setupSubscriptionObserver() {
        subscriptionCancellable = SubscriptionManager.shared.$isPremium
            .dropFirst() // Skip initial value
            .receive(on: RunLoop.main)
            .sink { [weak self] isPremium in
                if !isPremium {
                    print("⚠️ [LiveActivityManager] Subscription expired. Cleaning up...")
                    Task {
                        await self?.disableLiveActivity()
                        await self?.deleteTokensFromSupabase()
                    }
                }
            }
    }
    
    func fetchInitialState() async {
        guard let userId = SupabaseManager.shared.client.auth.currentSession?.user.id else { return }
        do {
            let response: PostgrestResponse<[TokenData]> = try await SupabaseManager.shared.client
                .from("live_activity_tokens")
                .select()
                .eq("user_id", value: userId)
                .limit(1)
                .execute()
            
            if let data = response.value.first {
                await MainActor.run {
                    self.selectedLeagueId = data.league_id
                }
            }
        } catch {
            print("❌ [Supabase] Error fetching initial Live Activity state: \(error)")
        }
    }
    
    func updateSelectedLeague(leagueId: String?) async {
        guard let userId = SupabaseManager.shared.client.auth.currentSession?.user.id else { return }
        
        // Update local state first for immediate UI response
        await MainActor.run {
            self.selectedLeagueId = leagueId
        }
        
        do {
            // 1. Fetch current data to preserve tokens
            let response: PostgrestResponse<[TokenData]> = try await SupabaseManager.shared.client
                .from("live_activity_tokens")
                .select()
                .eq("user_id", value: userId)
                .limit(1)
                .execute()
            
            var tokenData = response.value.first ?? TokenData(
                user_id: userId,
                push_to_start_token: nil,
                activity_token: nil,
                device_type: "ios",
                league_id: nil
            )
            
            tokenData.league_id = leagueId
            
            // 2. Upsert
            try await SupabaseManager.shared.client
                .from("live_activity_tokens")
                .upsert(tokenData)
                .execute()
            
            print("✅ [Supabase] League selection updated to: \(leagueId ?? "none")")
        } catch {
            print("❌ [Supabase] Error updating league selection: \(error)")
        }
    }
    
    func enablePushToStart() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("❌ Live Activities are not enabled in settings")
            return
        }
        
        await MainActor.run {
            self.isActivityEnabled = true
        }
        observePushToStartToken()
    }
    
    func disableLiveActivity() async {
        pushToStartTokenTask?.cancel()
        pushToStartTokenTask = nil
        await stopLiveActivity()
        await clearTokensFromSupabase()
        await MainActor.run {
            self.isActivityEnabled = false
            self.lastSavedToken = nil
        }
    }
    
    func observePushToStartToken() {
        if #available(iOS 17.2, *) {
            pushToStartTokenTask?.cancel()
            pushToStartTokenTask = Task {
                for await data in Activity<MatchLiveActivityAttributes>.pushToStartTokenUpdates {
                    let token = data.map { String(format: "%02x", $0) }.joined()
                    
                    if token == self.lastSavedToken {
                        continue
                    }
                    
                    print("🚀 Push-to-Start Token: \(token)")
                    await saveTokenToSupabase(token: token, type: "push_to_start", leagueId: nil)
                    
                    // Also start observing activity state changes to capture the update token when it starts
                    observeActivityStates()
                }
            }
        } else {
             print("⚠️ Push-to-Start requires iOS 17.2+")
        }
    }
    
    func observeActivityStates() {
        Task {
            for await activity in Activity<MatchLiveActivityAttributes>.activityUpdates {
                // Download flags for this activity
                Task {
                    AppGroupHelper.saveFlagToGroup(teamCode: activity.content.state.teams.home.code, urlString: activity.content.state.teams.home.flag)
                    AppGroupHelper.saveFlagToGroup(teamCode: activity.content.state.teams.away.code, urlString: activity.content.state.teams.away.flag)
                }
                
                Task {
                    for await tokenData in activity.pushTokenUpdates {
                        let token = tokenData.map { String(format: "%02x", $0) }.joined()
                        print("📡 Activity Update Token: \(token)")
                        await saveTokenToSupabase(token: token, type: "activity_token", leagueId: activity.attributes.leagueId)
                    }
                }
            }
        }
    }
    
    func stopLiveActivity() async {
        for activity in Activity<MatchLiveActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
    
    func saveTokenToSupabase(token: String, type: String, leagueId: Int?) async {
        guard isActivityEnabled else {
            print("⚠️ [LiveActivityManager] Skipping token save because activity is disabled.")
            return
        }
        guard let userId = SupabaseManager.shared.client.auth.currentSession?.user.id else { return }
        
        // 1. Fetch existing rows to preserve other token
        var currentData: TokenData?
        do {
            let response: PostgrestResponse<[TokenData]> = try await SupabaseManager.shared.client
                .from("live_activity_tokens")
                .select()
                .eq("user_id", value: userId)
                .limit(1)
                .execute()
            currentData = response.value.first
        } catch {
            print("ℹ️ [Supabase] No existing token row found or fetch failed: \(error)")
        }
        
        // 2. Update the relevant field
        var newTokenData = currentData ?? TokenData(
            user_id: userId,
            push_to_start_token: nil,
            activity_token: nil,
            device_type: "ios",
            league_id: nil
        )
        
        if type == "push_to_start" {
            newTokenData.push_to_start_token = token
        } else if type == "activity_token" {
            newTokenData.activity_token = token
            if let lId = leagueId {
                newTokenData.league_id = String(lId).trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        // 3. Upsert
        do {
            try await SupabaseManager.shared.client
                .from("live_activity_tokens")
                .upsert(newTokenData)
                .execute()
                
            print("✅ Token saved to Supabase: \(type)")
            if type == "push_to_start" {
                self.lastSavedToken = token
            }
            
        } catch {
            print("❌ Error saving token: \(error)")
        }
    }
    
    func clearTokensFromSupabase() async {
        guard let userId = SupabaseManager.shared.client.auth.currentSession?.user.id else { return }
        
        do {
            // Nullify the tokens instead of deleting the entire record to preserve user preferences (like league_id)
            let updateData: [String: String?] = ["push_to_start_token": nil, "activity_token": nil]
            try await SupabaseManager.shared.client
                .from("live_activity_tokens")
                .update(updateData)
                .eq("user_id", value: userId)
                .execute()
            
            print("✅ [Supabase] Tokens cleared for user \(userId)")
        } catch {
            print("❌ [Supabase] Error clearing tokens: \(error)")
        }
    }

    func deleteTokensFromSupabase() async {
        guard let userId = SupabaseManager.shared.client.auth.currentSession?.user.id else { return }
        
        do {
            try await SupabaseManager.shared.client
                .from("live_activity_tokens")
                .delete()
                .eq("user_id", value: userId)
                .execute()
            
            print("✅ [Supabase] All tokens deleted for user \(userId)")
        } catch {
            print("❌ [Supabase] Error deleting tokens: \(error)")
        }
    }
}

struct AppGroupHelper {
    static let groupId = "group.atharv.choughule.dev.commentarybox-liveactivity"
    
    static func saveFlagToGroup(teamCode: String, urlString: String) {
        guard let url = URL(string: urlString),
              let groupUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupId) else { return }
        
        let folder = groupUrl.appendingPathComponent("flags")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        
        let fileUrl = folder.appendingPathComponent("\(teamCode.lowercased()).png")
        
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data, let img = UIImage(data: data),
                  let resized = resizeImage(img, to: CGSize(width: 88, height: 60)) else { return } // 2x for retina-like quality
            
            if let pngData = resized.pngData() {
                try? pngData.write(to: fileUrl)
                print("✅ Flag saved for \(teamCode) at \(fileUrl.path)")
            }
        }.resume()
    }
    
    static func loadFlagPath(teamCode: String) -> String? {
        guard let groupUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupId) else {
            return nil
        }
        let fileUrl = groupUrl.appendingPathComponent("flags").appendingPathComponent("\(teamCode.lowercased()).png")
        return FileManager.default.fileExists(atPath: fileUrl.path) ? fileUrl.path : nil
    }
    
    private static func resizeImage(_ image: UIImage, to size: CGSize) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        image.draw(in: CGRect(origin: .zero, size: size))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage
    }
}

struct TokenData: Codable {
    let user_id: UUID
    var push_to_start_token: String?
    var activity_token: String?
    let device_type: String
    var league_id: String?
}
