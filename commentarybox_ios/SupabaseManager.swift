//
//  SupabaseManager.swift
//  commentarybox_ios
//
//  Created by Atharv  on 16/01/26.
//


import Foundation
import Supabase
import Combine
import PostgREST

struct UserProfile: Codable, Equatable {
    let id: UUID
    var full_name: String?
    var national_team_id: Int?
    var ipl_team_id: Int?
    var fav_player_id: Int?
    var mini_challenge_score: Int?
    var is_premium: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id
        case full_name
        case national_team_id
        case ipl_team_id
        case fav_player_id
        case mini_challenge_score
        case is_premium
    }
}

@MainActor
final class SupabaseManager: ObservableObject {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    @Published var isAuthenticated: Bool = false
    @Published var userProfile: UserProfile?

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://vgcfmpmgfcdtorxcwbrv.supabase.co")!,
            supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZnY2ZtcG1nZmNkdG9yeGN3YnJ2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc2MTcyNjAsImV4cCI6MjA4MzE5MzI2MH0.36Af-cd6O3ZN6YiB_tgAXFbZMTqfuY-6Q-8eA3lu4to",
            options: SupabaseClientOptions(
                auth: .init(emitLocalSessionAsInitialSession: true)
            )
        )

        Task {
            let session = client.auth.currentSession
            self.isAuthenticated = session != nil && !session!.isExpired

            // Listen for auth state changes
            for await state in client.auth.authStateChanges {
                self.isAuthenticated = state.session != nil && !state.session!.isExpired
                if self.isAuthenticated {
                    await fetchUserProfile()
                } else {
                    self.userProfile = nil
                }
            }
        }
    }

    func fetchUserProfile() async {
        guard let userId = client.auth.currentSession?.user.id else { return }
        do {
            let response: PostgrestResponse<[UserProfile]> = try await client
                .from("users")
                .select()
                .eq("id", value: userId.uuidString)
                .execute()
            
            self.userProfile = response.value.first
        } catch {
            print("❌ [Supabase] Error fetching user profile: \(error)")
        }
    }

    func updateUserProfile(_ profile: UserProfile) async throws {
        try await client
            .from("users")
            .upsert(profile)
            .execute()
        self.userProfile = profile
    }

    func updatePremiumStatus(isPremium: Bool) async {
        guard let userId = client.auth.currentSession?.user.id else { return }
        
        do {
            try await client
                .from("users")
                .update(["is_premium": isPremium])
                .eq("id", value: userId.uuidString)
                .execute()
            
            if var profile = userProfile {
                profile.is_premium = isPremium
                self.userProfile = profile
            }
            print("✅ [Supabase] Premium status updated in DB: \(isPremium)")
        } catch {
            print("❌ [Supabase] Error updating premium status: \(error)")
        }
    }

    func signOut() async throws {
        try await client.auth.signOut()
        isAuthenticated = false
    }

    // MARK: - Data Fetching

    func fetchPlayers() async throws -> [Player] {
        let response: PostgrestResponse<[Player]> = try await client
            .from("players")
            .select()
            .execute()
        return response.value
    }

    func fetchPlayer(id: Int) async throws -> Player? {
        let response: PostgrestResponse<[Player]> = try await client
            .from("players")
            .select()
            .eq("id", value: id)
            .execute()
        return response.value.first
    }

    func fetchTeams(type: String? = nil) async throws -> [Team] {
        let query = client.from("teams").select()
        
        if type?.lowercased() == "ipl" {
            let response: PostgrestResponse<[Team]> = try await query
                .eq("league_id", value: 1)
                .execute()
            return response.value
        } else if type?.lowercased() == "national" {
            let response: PostgrestResponse<[Team]> = try await query
                .or("league_id.neq.1,league_id.is.null")
                .execute()
            return response.value
        } else {
            let response: PostgrestResponse<[Team]> = try await query.execute()
            return response.value
        }
    }

    func fetchTeam(id: Int, isIpl: Bool = false) async throws -> Team? {
        let response: PostgrestResponse<[Team]> = try await client
            .from("teams")
            .select()
            .eq("id", value: id)
            .execute()
        return response.value.first
    }

    func fetchNationalTeamDetail(id: Int) async throws -> NationalTeamDetail? {
        let response: PostgrestResponse<[NationalTeamDetail]> = try await client
            .from("national_team_details")
            .select()
            .eq("team_id", value: id)
            .execute()
        return response.value.first
    }

    func fetchIplTeamDetail(id: Int) async throws -> IPLTeamDetail? {
        let response: PostgrestResponse<[IPLTeamDetail]> = try await client
            .from("ipl_team_details")
            .select()
            .eq("team_id", value: id)
            .execute()
        return response.value.first
    }

    func fetchStandings(seasonId: Int) async throws -> [LeagueStanding] {
        let response: PostgrestResponse<[LeagueStanding]> = try await client
            .from("league_standings")
            .select("*, teams(*)")
            .eq("season_id", value: seasonId)
            .order("position", ascending: true)
            .execute()
        return response.value
    }

    func fetchPlayers(for teamId: Int? = nil) async throws -> [Player] {
        var query = client.from("players").select()
        if let teamId = teamId {
            query = query.or("national_team_id.eq.\(teamId),ipl_team_id.eq.\(teamId)")
        }
        let response: PostgrestResponse<[Player]> = try await query.execute()
        
        var seenNames = Set<String>()
        return response.value.filter { player in
            guard !seenNames.contains(player.name) else { return false }
            seenNames.insert(player.name)
            return true
        }
    }

    func fetchFacts() async throws -> [Fact] {
        print("📊 Fetching from table: 'facts'")
        let response: PostgrestResponse<[Fact]> = try await client
            .from("facts")
            .select()
            .execute()
        print("📊 Facts response count: \(response.value.count)")
        print("📊 Facts response status: \(response.status)")
        return response.value
    }

    func fetchRules() async throws -> [Rule] {
        print("📊 Fetching from table: 'rules'")
        let response: PostgrestResponse<[Rule]> = try await client
            .from("rules")
            .select()
            .execute()
        print("📊 Rules response count: \(response.value.count)")
        print("📊 Rules response status: \(response.status)")
        return response.value
    }

    func fetchVenues() async throws -> [Venue] {
        print("📊 Fetching from table: 'venues'")
        let response: PostgrestResponse<[Venue]> = try await client
            .from("venues")
            .select()
            .execute()
        print("📊 Venues response count: \(response.value.count)")
        print("📊 Venues response status: \(response.status)")
        return response.value
    }

    // MARK: - Match Fetching

    func fetchLiveMatches() async throws -> [DBLiveMatch] {
        let response: PostgrestResponse<[DBLiveMatch]> = try await client
            .from("live_matches")
            .select("*, venues:venues(name), team1:teams!team1_id(name, team_code), team2:teams!team2_id(name, team_code)")
            .order("start_time", ascending: false)
            .execute()
        return response.value
    }

    func fetchUpcomingMatches() async throws -> [DBUpcomingMatch] {
        let response: PostgrestResponse<[DBUpcomingMatch]> = try await client
            .from("upcoming_matches")
            .select("*, venues:venues(name), team1:teams!team1_id(name, team_code), team2:teams!team2_id(name, team_code)")
            .order("start_time", ascending: true)
            .execute()
        return response.value
    }

    func fetchPreviousMatches() async throws -> [PreviousMatch] {
        let response: PostgrestResponse<[PreviousMatch]> = try await client
            .from("previous_matches")
            .select("*, venues:venues(name), toss_won:teams!tosswon_id(name, team_code), team1:teams!team1_id(name, team_code), team2:teams!team2_id(name, team_code)")
            .order("start_time", ascending: false)
            .execute()
        return response.value
    }



    // MARK: - Ranking Fetching

    func fetchPlayerRankings(format: RankingMatchFormat, category: PlayerRankingType) async throws -> [PlayerRanking] {
        let response: PostgrestResponse<[PlayerRanking]> = try await client
            .from("player_rankings")
            .select("*, players(*)")
            .eq("format", value: format.rawValue)
            .eq("category", value: category.rawValue)
            .order("position", ascending: true)
            .execute()
        
        var seenNames = Set<String>()
        return response.value.filter { ranking in
            guard let name = ranking.player?.name else { return true }
            guard !seenNames.contains(name) else { return false }
            seenNames.insert(name)
            return true
        }
    }

    func fetchTeamRankings(format: RankingMatchFormat) async throws -> [TeamRanking] {
        let response: PostgrestResponse<[TeamRanking]> = try await client
            .from("team_rankings")
            .select("*, teams(*)")
            .eq("format", value: format.rawValue)
            .order("position", ascending: true)
            .execute()
        
        var seenNames = Set<String>()
        return response.value.filter { ranking in
            guard let name = ranking.team?.name else { return true }
            guard !seenNames.contains(name) else { return false }
            seenNames.insert(name)
            return true
        }
    }

    // MARK: - User & Favorites

    func fetchFavorites(type: String) async throws -> [Int] {
        guard let userId = client.auth.currentSession?.user.id else { return [] }
        
        let response: PostgrestResponse<[AnyCodable]> = try await client
            .from("favorites")
            .select("ref_id")
            .eq("user_id", value: userId)
            .eq("type", value: type)
            .execute()
        
        return response.value.compactMap { dict -> Int? in
            if let val = dict.value as? [String: Any], let refId = val["ref_id"] as? Int {
                return refId
            }
            return nil
        }
    }

    // MARK: - Player Career Fetching

    func fetchPlayerCareer(for playerId: Int) async throws -> [PlayerCareer] {
        print("🔍 [Supabase] Fetching career for player: \(playerId)")
        let response: PostgrestResponse<[PlayerCareer]> = try await client
            .from("player_career")
            .select()
            .eq("player_id", value: playerId)
            .execute()
        
        print("🔍 [Supabase] Career fetch response count: \(response.value.count)")
        if response.value.isEmpty {
            print("⚠️ [Supabase] No career data found for player: \(playerId)")
        }
        return response.value
    }

    // MARK: - Detailed Match Fetching

    func fetchDetailedMatchData(matchId: Int, isLive: Bool) async throws -> DetailedMatchData {
        let prefix = isLive ? "live" : "previous"
        
        // 1. Fetch Match Record
        if isLive {
            let response: PostgrestResponse<[DBLiveMatch]> = try await client
                .from("live_matches")
                .select("*, venues:venues(name), team1:teams!team1_id(name, team_code), team2:teams!team2_id(name, team_code)")
                .eq("match_id", value: matchId)
                .execute()
            
            guard let match = response.value.first else {
                throw NSError(domain: "SupabaseManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "Match not found"])
            }
            
            // Fetch stats using matchId
            let batting = try await fetchBattingStats(prefix: prefix, matchId: matchId)
            let bowling = try await fetchBowlingStats(prefix: prefix, matchId: matchId)
            
            return DetailedMatchData(
                matchId: match.matchId,
                matchType: match.matchType,
                team1Id: match.team1Id,
                team2Id: match.team2Id,
                venue: match.venueName,
                startTime: match.startTime,
                status: match.status,
                team1Name: match.team1?.name,
                team1Code: match.team1?.teamCode,
                team2Name: match.team2?.name,
                team2Code: match.team2?.teamCode,
                team1Runs: match.team1Runs,
                team1Wickets: match.team1Wickets,
                team1Overs: match.team1Overs,
                team2Runs: match.team2Runs,
                team2Wickets: match.team2Wickets,
                team2Overs: match.team2Overs,
                batting: batting,
                bowling: bowling
            )
            
        } else {
            let response: PostgrestResponse<[PreviousMatch]> = try await client
                .from("previous_matches")
                .select("*, venues:venues(name), toss_won:teams!tosswon_id(name, team_code), team1:teams!team1_id(name, team_code), team2:teams!team2_id(name, team_code)")
                .eq("match_id", value: matchId)
                .execute()
            
            guard let match = response.value.first else {
                throw NSError(domain: "SupabaseManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "Match not found"])
            }
            
            // Fetch stats using matchId
            let batting = try await fetchBattingStats(prefix: prefix, matchId: matchId)
            let bowling = try await fetchBowlingStats(prefix: prefix, matchId: matchId)
            
            return DetailedMatchData(
                matchId: match.matchId,
                matchType: match.matchType,
                team1Id: match.team1Id,
                team2Id: match.team2Id,
                venue: match.venueName,
                startTime: match.startTime,
                status: match.status,
                team1Name: match.team1?.name,
                team1Code: match.team1?.teamCode,
                team2Name: match.team2?.name,
                team2Code: match.team2?.teamCode,
                team1Runs: match.team1Runs,
                team1Wickets: match.team1Wickets,
                team1Overs: match.team1Overs,
                team2Runs: match.team2Runs,
                team2Wickets: match.team2Wickets,
                team2Overs: match.team2Overs,
                batting: batting,
                bowling: bowling
            )
        }
    }

    private func fetchBattingStats(prefix: String, matchId: Int) async throws -> [BattingStat] {
        let response: PostgrestResponse<[BattingStat]> = try await client
            .from("\(prefix)_batting")
            .select("*, players(*)")
            .eq("match_id", value: matchId)
            .execute()
        return response.value
    }

    private func fetchBowlingStats(prefix: String, matchId: Int) async throws -> [BowlingStat] {
        let response: PostgrestResponse<[BowlingStat]> = try await client
            .from("\(prefix)_bowling")
            .select("*, players(*)")
            .eq("match_id", value: matchId)
            .execute()
        return response.value
    }

    
    // MARK: - Mini Challenges
    
    func fetchMiniChallenges(category: String? = nil) async throws -> [MiniChallenge] {
        var query = client.from("mini_challenges").select()
        if let category = category {
            query = query.eq("category", value: category)
        }
        let response: PostgrestResponse<[MiniChallenge]> = try await query.execute()
        return response.value
    }
    
    func fetchChallengeCategories() async throws -> [String] {
        let response: PostgrestResponse<[AnyCodable]> = try await client
            .from("mini_challenges")
            .select("category")
            .execute()
        
        let categories = response.value.compactMap { dict -> String? in
            if let val = dict.value as? [String: Any], let category = val["category"] as? String {
                return category
            }
            return nil
        }
        
        // Return unique categories
        return Array(Set(categories)).sorted()
    }
    
    func fetchUserScore(category: String) async throws -> Int {
        guard let userId = client.auth.currentSession?.user.id else { return 0 }
        
        let response: PostgrestResponse<[UserChallengeScore]> = try await client
            .from("user_challenge_scores")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("category", value: category)
            .execute()
        
        return response.value.first?.score ?? 0
    }
    
    func updateCategoryScore(category: String, score: Int) async throws {
        guard let userId = client.auth.currentSession?.user.id else { return }
        
        // Upsert the score using a temporary Encodable struct for type safety
        struct UpdateScore: Encodable {
            let user_id: String
            let category: String
            let score: Int
            let updated_at: String
        }
        
        let scoreData = UpdateScore(
            user_id: userId.uuidString,
            category: category,
            score: score,
            updated_at: PostgresDateFormatter.full.string(from: Date())
        )
        
        try await client
            .from("user_challenge_scores")
            .upsert(scoreData)
            .execute()
            
        // After upserting a specific category score, recalculate the global total
        await recalculateTotalScore()
    }
    
    private func recalculateTotalScore() async {
        guard let userId = client.auth.currentSession?.user.id,
              var profile = userProfile else { return }
              
        do {
            // 1. Fetch all scores for this user across all categories
            let response: PostgrestResponse<[UserChallengeScore]> = try await client
                .from("user_challenge_scores")
                .select()
                .eq("user_id", value: userId.uuidString)
                .execute()
                
            // 2. Sum them up
            let total = response.value.reduce(0) { $0 + $1.score }
            
            // 3. Update the users table
            try await client
                .from("users")
                .update(["mini_challenge_score": total])
                .eq("id", value: userId.uuidString)
                .execute()
                
            // 4. Update local state
            profile.mini_challenge_score = total
            self.userProfile = profile
            
            print("✅ [Supabase] Total score recalculated: \(total)")
        } catch {
            print("❌ [Supabase] Error recalculating total score: \(error)")
        }
    }
    
    func resetCategoryScore(category: String) async throws {
        try await updateCategoryScore(category: category, score: 0)
    }
    
    func fetchLeaderboard(category: String, limit: Int = 10) async throws -> [LeaderboardEntry] {
        // Fetch scores with user information for a specific category
        // Use a left join (users(full_name)) instead of inner join (users!inner(full_name))
        // so that deleted users still have their scores shown on the leaderboard.
        let response: PostgrestResponse<[AnyCodable]> = try await client
            .from("user_challenge_scores")
            .select("score, users(full_name)")
            .eq("category", value: category)
            .order("score", ascending: false)
            .limit(limit)
            .execute()
        
        var entries: [LeaderboardEntry] = []
        for (index, item) in response.value.enumerated() {
            if let dict = item.value as? [String: Any],
               let score = dict["score"] as? Int {
                
                // For deleted users, `users` might be nil or empty, or `full_name` might be nil
                let usersDict = dict["users"] as? [String: Any]
                let fetchedName = usersDict?["full_name"] as? String ?? ""
                let fullName = fetchedName.isEmpty ? "Anonymous Player" : fetchedName
                
                entries.append(LeaderboardEntry(
                    userName: fullName,
                    score: score,
                    rank: index + 1
                ))
            }
        }
        
        return entries
    }
    
    func fetchGlobalLeaderboard(limit: Int = 5) async throws -> [LeaderboardEntry] {
        // Fetch top users by total mini_challenge_score
        let response: PostgrestResponse<[UserProfile]> = try await client
            .from("users")
            .select()
            .gt("mini_challenge_score", value: 0)
            .order("mini_challenge_score", ascending: false)
            .limit(limit)
            .execute()
        
        return response.value.enumerated().map { (index, profile) in
            let fetchedName = profile.full_name ?? ""
            let fullName = fetchedName.isEmpty ? "Anonymous Player" : fetchedName
            
            return LeaderboardEntry(
                userName: fullName,
                score: profile.mini_challenge_score ?? 0,
                rank: index + 1
            )
        }
    }

    // MARK: - Real-time Observations

    func observeTable(_ table: String) -> AsyncStream<Void> {
        AsyncStream { continuation in
            let channel = client.channel("public:\(table)")

            _ = channel.onPostgresChange(AnyAction.self, schema: "public", table: table) { change in
                print("🔔 [Supabase] Realtime change in \(table): \(change)")
                continuation.yield()
            }

            Task {
                try? await channel.subscribeWithError()
            }

            continuation.onTermination = { @Sendable _ in
                Task {
                    await self.client.removeChannel(channel)
                }
            }
        }
    }

    func observeLiveMatches() -> AsyncThrowingStream<[DBLiveMatch], Error> {
        AsyncThrowingStream { continuation in
            let table = "live_matches"
            let channel = client.channel("public:\(table)")

            // Initial fetch
            Task {
                do {
                    let matches = try await fetchLiveMatches()
                    continuation.yield(matches)
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            // Listen for changes
            _ = channel.onPostgresChange(AnyAction.self, schema: "public", table: table) { _ in
                Task {
                    do {
                        let matches = try await self.fetchLiveMatches()
                        continuation.yield(matches)
                    } catch {
                        continuation.finish(throwing: error)
                    }
                }
            }

            Task {
                do {
                    try await channel.subscribeWithError()
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            continuation.onTermination = { @Sendable _ in
                Task {
                    await self.client.removeChannel(channel)
                }
            }
        }
    }

    func observeUpcomingMatches() -> AsyncThrowingStream<[DBUpcomingMatch], Error> {
        AsyncThrowingStream { continuation in
            let table = "upcoming_matches"
            let channel = client.channel("public:\(table)")

            // Initial fetch
            Task {
                do {
                    let matches = try await fetchUpcomingMatches()
                    continuation.yield(matches)
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            // Listen for changes
            _ = channel.onPostgresChange(AnyAction.self, schema: "public", table: table) { _ in
                Task {
                    do {
                        let matches = try await self.fetchUpcomingMatches()
                        continuation.yield(matches)
                    } catch {
                        continuation.finish(throwing: error)
                    }
                }
            }

            Task {
                do {
                    try await channel.subscribeWithError()
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            continuation.onTermination = { @Sendable _ in
                Task {
                    await self.client.removeChannel(channel)
                }
            }
        }
    }

    func observeDetailedMatchData(matchId: Int, isLive: Bool) -> AsyncStream<DetailedMatchData> {
        AsyncStream { continuation in
            let prefix = isLive ? "live" : "previous"
            let matchTable = "\(prefix)_matches"
            let battingTable = "\(prefix)_batting"
            let bowlingTable = "\(prefix)_bowling"

            let channel = client.channel("match-\(matchId)")

            // Initial fetch
            Task {
                if let data = try? await fetchDetailedMatchData(matchId: matchId, isLive: isLive) {
                    continuation.yield(data)
                }
            }

            let refetch: @Sendable (AnyAction) -> Void = { _ in
                Task {
                    if let data = try? await self.fetchDetailedMatchData(matchId: matchId, isLive: isLive) {
                        continuation.yield(data)
                    }
                }
            }

            _ = channel.onPostgresChange(AnyAction.self, schema: "public", table: matchTable,
                                         filter: "match_id=eq.\(matchId)", callback: refetch)
            _ = channel.onPostgresChange(AnyAction.self, schema: "public", table: battingTable,
                                         filter: "match_id=eq.\(matchId)", callback: refetch)
            _ = channel.onPostgresChange(AnyAction.self, schema: "public", table: bowlingTable,
                                         filter: "match_id=eq.\(matchId)", callback: refetch)

            Task {
                try? await channel.subscribeWithError()
            }

            continuation.onTermination = { @Sendable _ in
                Task {
                    await self.client.removeChannel(channel)
                }
            }
        }
    }
}
