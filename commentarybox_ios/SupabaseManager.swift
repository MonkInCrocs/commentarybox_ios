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
    var national_team_id: UUID?
    var ipl_team_id: UUID?
    var fav_player_id: UUID?
    var mini_challenge_score: Int?
    
    enum CodingKeys: String, CodingKey {
        case id
        case full_name
        case national_team_id
        case ipl_team_id
        case fav_player_id
        case mini_challenge_score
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

    func fetchPlayer(id: UUID) async throws -> Player? {
        let response: PostgrestResponse<[Player]> = try await client
            .from("players")
            .select()
            .eq("id", value: id)
            .execute()
        return response.value.first
    }

    func fetchTeams(type: String? = nil) async throws -> [Team] {
        var query = client.from("teams").select()
        if let type = type {
            query = query.eq("team_type", value: type)
        }
        let response: PostgrestResponse<[Team]> = try await query.execute()
        return response.value
    }

    func fetchTeam(id: UUID) async throws -> Team? {
        let response: PostgrestResponse<[Team]> = try await client
            .from("teams")
            .select()
            .eq("id", value: id)
            .execute()
        return response.value.first
    }

    func fetchNationalTeamDetail(id: UUID) async throws -> NationalTeamDetail? {
        let response: PostgrestResponse<[NationalTeamDetail]> = try await client
            .from("national_team_details")
            .select()
            .eq("team_id", value: id)
            .execute()
        return response.value.first
    }

    func fetchIplTeamDetail(id: UUID) async throws -> IPLTeamDetail? {
        let response: PostgrestResponse<[IPLTeamDetail]> = try await client
            .from("ipl_team_details")
            .select()
            .eq("team_id", value: id)
            .execute()
        return response.value.first
    }

    func fetchPlayers(for teamId: UUID? = nil) async throws -> [Player] {
        var query = client.from("players").select()
        if let teamId = teamId {
            query = query.or("national_team_id.eq.\(teamId.uuidString),ipl_team_id.eq.\(teamId.uuidString)")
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

    func fetchLiveMatches() async throws -> [(MatchInfo, DBLiveMatch)] {
        // 1. Try Join (Primary method)
        do {
            let response: PostgrestResponse<[LiveMatchWithInfo]> = try await client
                .from("live_matches")
                .select("*, match_info(*)")
                .execute()
            
            let joinResult = response.value.compactMap { join -> (MatchInfo, DBLiveMatch)? in
                if let info = join.matchInfo?.items.first {
                    return (info, join.liveMatch)
                }
                return nil
            }
            
            if !joinResult.isEmpty {
                return joinResult
            }
        } catch {
            print("⚠️ [Supabase] Live matches join fetch/decode issue: \(error)")
        }
        
        // 2. Fallback: Fetch separately
        do {
            let liveData: PostgrestResponse<[DBLiveMatch]> = try await client
                .from("live_matches")
                .select()
                .execute()
                
            var fallbackResult: [(MatchInfo, DBLiveMatch)] = []
            for live in liveData.value {
                guard let matchId = live.matchId else { continue }
                let infoResponse: PostgrestResponse<[MatchInfo]> = try await client
                    .from("match_info")
                    .select()
                    .eq("id", value: matchId)
                    .execute()
                
                if let info = infoResponse.value.first {
                    fallbackResult.append((info, live))
                }
            }
            return fallbackResult
        } catch {
            print("❌ [Supabase] Live matches fallback fetch failed: \(error)")
            throw error
        }
    }

    func fetchUpcomingMatches() async throws -> [(MatchInfo, DBUpcomingMatch)] {
        print("🔍 [DEBUG] Fetching upcoming matches...")
        // 1. Fetch matches with explicit schedule entries
        let response: PostgrestResponse<[UpcomingMatchWithInfo]> = try await client
            .from("upcoming_matches")
            .select("*, match_info(*)")
            .execute()
        
        if let first = response.value.first {
             print("🔍 [DEBUG] Upcoming Join match_info items: \(first.matchInfo?.items.count ?? 0)")
        }
        
        let explicitUpcoming = response.value.compactMap { join -> (MatchInfo, DBUpcomingMatch)? in
            guard let info = join.matchInfo?.items.first else { return nil }
            return (info, join.upcomingMatch)
        }
        
        // Second, fetch ALL matches from match_info that are in the future
        // to handle matches added purely to match_info
        let nowString = PostgresDateFormatter.full.string(from: Date())
        let infoResponse: PostgrestResponse<[MatchInfo]> = try await client
            .from("match_info")
            .select()
            .gt("start_time", value: nowString)
            .execute()
            
        var consolidated = explicitUpcoming
        let explicitIds = Set(explicitUpcoming.map { $0.0.id })
        
        for info in infoResponse.value {
            if !explicitIds.contains(info.id) {
                consolidated.append((info, DBUpcomingMatch(id: info.id, dateString: info.startTimeString)))
            }
        }
        
        return consolidated.sorted { ($0.0.startTime ?? Date.distantFuture) < ($1.0.startTime ?? Date.distantFuture) }
    }

    func fetchPreviousMatches() async throws -> [(MatchInfo, PreviousMatch)] {
        let response: PostgrestResponse<[PreviousMatchWithInfo]> = try await client
            .from("previous_matches")
            .select("*, match_info(*)")
            .execute()
            
        return response.value.compactMap { join in
            guard let info = join.matchInfo?.items.first else { return nil }
            return (info, join.previousMatch)
        }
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

    func fetchFavorites(type: String) async throws -> [UUID] {
        guard let userId = client.auth.currentSession?.user.id else { return [] }
        
        let response: PostgrestResponse<[AnyCodable]> = try await client
            .from("favorites")
            .select("ref_id")
            .eq("user_id", value: userId)
            .eq("type", value: type)
            .execute()
        
        return response.value.compactMap { dict -> UUID? in
            if let val = dict.value as? [String: Any], let refIdStr = val["ref_id"] as? String {
                return UUID(uuidString: refIdStr)
            }
            return nil
        }
    }

    // MARK: - Player Career Fetching

    func fetchPlayerCareer(for playerId: UUID) async throws -> [PlayerCareer] {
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

    func fetchDetailedMatchData(matchId: UUID, isLive: Bool) async throws -> DetailedMatchData {
        let prefix = isLive ? "live" : "previous"
        let matchesTable = isLive ? "live_matches" : "previous_matches"
        
        // 1. Fetch Match Info
        let infoResponse: PostgrestResponse<[MatchInfo]> = try await client
            .from("match_info")
            .select()
            .eq("id", value: matchId)
            .execute()
            
        guard let info = infoResponse.value.first else {
            throw NSError(domain: "SupabaseManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "Match not found"])
        }
        
        // 2. Resolve the correct ID for detail tables
        // Detail tables reference 'previous_matches.id' or 'live_matches.id', NOT 'match_info.id'
        let idLookupResponse: PostgrestResponse<[AnyCodable]> = try await client
            .from(matchesTable)
            .select("id")
            .eq("match_id", value: matchId)
            .execute()
            
        guard let lookupResult = idLookupResponse.value.first,
              let lookupDict = lookupResult.value as? [String: Any],
              let specificMatchIdStr = lookupDict["id"] as? String,
              let specificMatchId = UUID(uuidString: specificMatchIdStr) else {
            // Fallback or error if sub-record missing
             print("Warning: Could not find \(matchesTable) record for match \(matchId)")
             return DetailedMatchData(
                 info: info,
                 batting: [], bowling: [], wickets: [], powerplays: [], partnerships: []
             )
        }
        
        // 3. Fetch Batting
        let battingResponse: PostgrestResponse<[BattingStat]> = try await client
            .from("\(prefix)_batting")
            .select("*, players(*)")
            .eq("match_id", value: specificMatchId)
            .execute()
        
        // 4. Fetch Bowling
        let bowlingResponse: PostgrestResponse<[BowlingStat]> = try await client
            .from("\(prefix)_bowling")
            .select("*, players(*)")
            .eq("match_id", value: specificMatchId)
            .execute()
        
        // 5. Fetch Wickets
        let wicketsResponse: PostgrestResponse<[Wicket]> = try await client
            .from("\(prefix)_wickets")
            .select("*, players(*)")
            .eq("match_id", value: specificMatchId)
            .execute()
        
        // 6. Fetch Powerplays
        let powerplaysResponse: PostgrestResponse<[Powerplay]> = try await client
            .from("\(prefix)_powerplays")
            .select()
            .eq("match_id", value: specificMatchId)
            .execute()
            
        // 7. Fetch Partnerships
        let partnershipsResponse: PostgrestResponse<[Partnership]> = try await client
            .from("\(prefix)_partnerships")
            .select("*, player1:players!player1_id(*), player2:players!player2_id(*)")
            .eq("match_id", value: specificMatchId)
            .execute()

        return DetailedMatchData(
            info: info,
            batting: battingResponse.value,
            bowling: bowlingResponse.value,
            wickets: wicketsResponse.value,
            powerplays: powerplaysResponse.value,
            partnerships: partnershipsResponse.value
        )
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
        let response: PostgrestResponse<[AnyCodable]> = try await client
            .from("user_challenge_scores")
            .select("score, users!inner(full_name)")
            .eq("category", value: category)
            .order("score", ascending: false)
            .limit(limit)
            .execute()
        
        var entries: [LeaderboardEntry] = []
        for (index, item) in response.value.enumerated() {
            if let dict = item.value as? [String: Any],
               let score = dict["score"] as? Int,
               let usersDict = dict["users"] as? [String: Any],
               let fullName = usersDict["full_name"] as? String {
                entries.append(LeaderboardEntry(
                    userName: fullName,
                    score: score,
                    rank: index + 1
                ))
            }
        }
        
        return entries
    }
    
    func fetchGlobalLeaderboard(limit: Int = 10) async throws -> [LeaderboardEntry] {
        // Fetch top users by total mini_challenge_score
        let response: PostgrestResponse<[UserProfile]> = try await client
            .from("users")
            .select()
            .not("full_name", operator: .is, value: "null")
            .order("mini_challenge_score", ascending: false)
            .limit(limit)
            .execute()
        
        return response.value.enumerated().map { (index, profile) in
            LeaderboardEntry(
                userName: profile.full_name ?? "Unknown",
                score: profile.mini_challenge_score ?? 0,
                rank: index + 1
            )
        }
    }
}
