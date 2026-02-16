import Foundation
import Supabase

class SupabaseWidgetManager {
    static let shared = SupabaseWidgetManager()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://vgcfmpmgfcdtorxcwbrv.supabase.co")!,
            supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZnY2ZtcG1nZmNkdG9yeGN3YnJ2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc2MTcyNjAsImV4cCI6MjA4MzE5MzI2MH0.36Af-cd6O3ZN6YiB_tgAXFbZMTqfuY-6Q-8eA3lu4to"
        )
    }
    
    func fetchNextMatch() async throws -> CountdownMatchData? {
        let matches = try await fetchUpcomingMatches(limit: 1)
        guard let match = matches.first else { return nil }
        
        return CountdownMatchData(
            team1Name: match.team1Name,
            team1LogoData: match.team1LogoData,
            team2Name: match.team2Name,
            team2LogoData: match.team2LogoData,
            startTime: match.startTime,
            matchName: match.matchName
        )
    }
    
    func fetchUpcomingMatches(limit: Int = 3) async throws -> [UpcomingMatch] {
        let response: PostgrestResponse<[MatchInfo]> = try await client
            .from("upcoming_matches")
            .select()
            .order("start_time", ascending: true)
            .limit(limit)
            .execute()
        
        var upcomingMatches: [UpcomingMatch] = []
        
        for info in response.value {
            var team1Name = "Team 1"
            var team1LogoData: Data? = nil
            var team2Name = "Team 2"
            var team2LogoData: Data? = nil
            
            if let t1Id = info.team1Id {
                let t1: PostgrestResponse<[Team]> = try await client.from("teams").select().eq("id", value: t1Id).execute()
                if let team = t1.value.first {
                    team1Name = team.name
                    if let logoStr = team.logo ?? team.teamFlag {
                        team1LogoData = await fetchImageData(url: logoStr)
                    }
                }
            }
            
            if let t2Id = info.team2Id {
                let t2: PostgrestResponse<[Team]> = try await client.from("teams").select().eq("id", value: t2Id).execute()
                if let team = t2.value.first {
                    team2Name = team.name
                    if let logoStr = team.logo ?? team.teamFlag {
                        team2LogoData = await fetchImageData(url: logoStr)
                    }
                }
            }
            
            let matchNameString = (team1Name != "Team 1" && team2Name != "Team 2") ? "\(team1Name) VS \(team2Name)" : (info.matchName ?? "UPCOMING MATCH")
            
            let match = UpcomingMatch(
                team1Name: team1Name,
                team1LogoData: team1LogoData,
                team2Name: team2Name,
                team2LogoData: team2LogoData,
                startTime: info.startTime ?? Date().addingTimeInterval(3600),
                matchName: matchNameString,
                venueName: info.venue ?? "TBA"
            )
            upcomingMatches.append(match)
        }
        
        return upcomingMatches
    }
    
    func fetchPlayerSpotlight(playerId: Int? = nil) async throws -> PlayerSpotlightData? {
        // 1. Fetch player
        let dbPlayer: DBPlayer
        if let id = playerId {
            let res: PostgrestResponse<[DBPlayer]> = try await client.from("players").select().eq("id", value: id).execute()
            guard let player = res.value.first else { return nil }
            dbPlayer = player
        } else {
            // Fallback to random if no ID provided
            let playersRes: PostgrestResponse<[DBPlayer]> = try await client
                .from("players")
                .select()
                .limit(10)
                .execute()
            guard let player = playersRes.value.randomElement() else { return nil }
            dbPlayer = player
        }
        
        // 2. Fetch team for flag and name
        var teamName = "IND"
        var teamFlagData: Data? = nil
        
        if let teamId = dbPlayer.nationalTeamId {
            let teamRes: PostgrestResponse<[Team]> = try await client.from("teams").select().eq("id", value: teamId).execute()
            if let team = teamRes.value.first {
                teamName = String(team.name.prefix(3)).uppercased()
                if let flagUrl = team.teamFlag {
                    teamFlagData = await fetchImageData(url: flagUrl)
                }
            }
        }
        
        let playerPhotoData: Data? = if let photoUrl = dbPlayer.photo { await fetchImageData(url: photoUrl) } else { nil }
        
        return PlayerSpotlightData(
            playerId: dbPlayer.id,
            name: dbPlayer.name.uppercased(),
            teamName: teamName,
            teamFlagData: teamFlagData,
            playerPhotoData: playerPhotoData,
            matches: "\(dbPlayer.matchesPlayed ?? 0)",
            wickets: "\(dbPlayer.wickets ?? 0)",
            average: dbPlayer.average != nil ? String(format: "%.1f", dbPlayer.average!) : "0.0",
            strikeRate: dbPlayer.strikeRate != nil ? String(format: "%.1f", dbPlayer.strikeRate!) : "0.0"
        )
    }

    func fetchAllTeams() async throws -> [Team] {
        let response: PostgrestResponse<[Team]> = try await client
            .from("teams")
            .select()
            .order("name", ascending: true)
            .execute()
        return response.value
    }
    
    func fetchTeamSpotlight(teamId: Int? = nil) async throws -> TeamSpotlightData? {
        // 1. Fetch team
        var targetTeam: Team? = nil
        if let id = teamId {
            let res: PostgrestResponse<[Team]> = try await client.from("teams").select().eq("id", value: id).execute()
            targetTeam = res.value.first
        } else {
            // Default: first from teams (sorted by name)
            let res: PostgrestResponse<[Team]> = try await client.from("teams").select().order("name", ascending: true).limit(1).execute()
            targetTeam = res.value.first
        }
        
        guard let team = targetTeam else { return nil }
        
        // 2. Fetch National Team Details (for captain/coach)
        var captainName = "TBA"
        var coachName = "TBA"
        
        let detailsRes: PostgrestResponse<[DBNationalTeamDetail]> = try await client
            .from("national_team_details")
            .select()
            .eq("team_id", value: team.id)
            .execute()
            
        if let details = detailsRes.value.first {
            coachName = details.currentCoach ?? "TBA"
            if let captainId = details.currentCaptainPlayerId {
                let captainRes: PostgrestResponse<[DBPlayer]> = try await client.from("players").select().eq("id", value: captainId).execute()
                captainName = captainRes.value.first?.name ?? "TBA"
            }
        }
        
        // 3. Fetch Rankings
        var testRank = "-"
        var odiRank = "-"
        var t20Rank = "-"
        
        let rankingRes: PostgrestResponse<[DBTeamRanking]> = try await client
            .from("team_rankings")
            .select()
            .eq("team_id", value: team.id)
            .execute()
            
        for rank in rankingRes.value {
            let pos = rank.position != nil ? "\(rank.position!)" : "-"
            switch rank.format?.uppercased() {
            case "TEST": testRank = pos
            case "ODI": odiRank = pos
            case "T20I": t20Rank = pos
            default: break
            }
        }
        
        // 4. Fetch Images
        let effectiveLogoUrl = team.logo ?? team.teamFlag
        let logoData: Data? = if let url = effectiveLogoUrl { await fetchImageData(url: url) } else { nil }
        let flagData: Data? = if let flagUrl = team.teamFlag { await fetchImageData(url: flagUrl) } else { nil }
        
        // 5. Fetch Matches for Large Widget
        var previousMatch: SpotlightMatch? = nil
        var upcomingMatch: SpotlightMatch? = nil
        
        // Previous Match
        let prevRes: PostgrestResponse<[DBPreviousMatch]> = try await client
            .from("previous_matches")
            .select("*, venues(name)")
            .or("team1_id.eq.\(team.id),team2_id.eq.\(team.id)")
            .order("start_time", ascending: false)
            .limit(1)
            .execute()
            
        if let dbPrev = prevRes.value.first {
            previousMatch = SpotlightMatch(
                team1Name: dbPrev.team1Id == team.id ? team.name : "Opponent",
                team1LogoData: nil, // Simplified for now
                team1Score: dbPrev.team1Id == team.id ? (dbPrev.team1Runs != nil ? "\(dbPrev.team1Runs!)" : nil) : (dbPrev.team2Runs != nil ? "\(dbPrev.team2Runs!)" : nil),
                team2Name: dbPrev.team2Id == team.id ? team.name : "Opponent",
                team2LogoData: nil,
                team2Score: dbPrev.team2Id == team.id ? (dbPrev.team2Runs != nil ? "\(dbPrev.team2Runs!)" : nil) : (dbPrev.team1Runs != nil ? "\(dbPrev.team1Runs!)" : nil),
                result: "Result TBD",
                date: dbPrev.startTime,
                location: dbPrev.venueName
            )
        }
        
        // Upcoming Match
        let response: PostgrestResponse<[MatchInfo]> = try await client
            .from("upcoming_matches")
            .select()
            .or("team1_id.eq.\(team.id),team2_id.eq.\(team.id)")
            .order("start_time", ascending: true)
            .limit(1)
            .execute()
            
        if let info = response.value.first {
            upcomingMatch = SpotlightMatch(
                team1Name: info.team1Id == team.id ? team.name : "Opponent",
                team1LogoData: nil,
                team1Score: nil,
                team2Name: info.team2Id == team.id ? team.name : "Opponent",
                team2LogoData: nil,
                team2Score: nil,
                result: nil,
                date: info.startTime,
                location: info.venue
            )
        }
        
        return TeamSpotlightData(
            teamId: team.id,
            name: team.name.uppercased(),
            logoData: logoData,
            flagData: flagData,
            captain: captainName,
            coach: coachName,
            testRank: testRank,
            odiRank: odiRank,
            t20Rank: t20Rank,
            previousMatch: previousMatch,
            upcomingMatch: upcomingMatch
        )
    }

    func fetchAllPlayers() async throws -> [DBPlayer] {
        let response: PostgrestResponse<[DBPlayer]> = try await client
            .from("players")
            .select()
            .order("name", ascending: true)
            .execute()
        return response.value
    }
    
    func fetchPreviousMatches(limit: Int = 3) async throws -> [PreviousWidgetMatch] {
        // Fetch from previous_matches table
        let response: PostgrestResponse<[DBPreviousMatch]> = try await client
            .from("previous_matches")
            .select("*, venues(name)")
            .order("archived_at", ascending: false)
            .limit(limit)
            .execute()
        
        var matches: [PreviousWidgetMatch] = []
        
        for dbMatch in response.value {
            var team1Name = "Team 1"
            var team1LogoData: Data? = nil
            var team2Name = "Team 2"
            var team2LogoData: Data? = nil
            
            if let t1Id = dbMatch.team1Id {
                let t1: PostgrestResponse<[Team]> = try await client.from("teams").select().eq("id", value: t1Id).execute()
                if let team = t1.value.first {
                    team1Name = team.name
                    if let logoStr = team.logo ?? team.teamFlag {
                        team1LogoData = await fetchImageData(url: logoStr)
                    }
                }
            }
            
            if let t2Id = dbMatch.team2Id {
                let t2: PostgrestResponse<[Team]> = try await client.from("teams").select().eq("id", value: t2Id).execute()
                if let team = t2.value.first {
                    team2Name = team.name
                    if let logoStr = team.logo ?? team.teamFlag {
                        team2LogoData = await fetchImageData(url: logoStr)
                    }
                }
            }
            
            // Extract winner name
            var winnerName = ""
            if let winnerId = dbMatch.winnerId {
                let wRes: PostgrestResponse<[Team]> = try await client.from("teams").select().eq("id", value: winnerId).execute()
                if let team = wRes.value.first {
                    winnerName = team.name
                }
            }
            
            let resultString = winnerName.isEmpty ? "Result Pending" : "Winner: \(winnerName)"
            
            let match = PreviousWidgetMatch(
                team1Name: team1Name,
                team1LogoData: team1LogoData,
                team1Score: dbMatch.team1Runs != nil ? "\(dbMatch.team1Runs!)" : "Score TBD",
                team2Name: team2Name,
                team2LogoData: team2LogoData,
                team2Score: dbMatch.team2Runs != nil ? "\(dbMatch.team2Runs!)" : "Score TBD",
                resultString: resultString,
                date: dbMatch.startTime ?? Date()
            )
            matches.append(match)
        }
        
        return matches
    }
    
    func fetchTopRankings(type: RankingType, limit: Int = 3) async throws -> [RankingEntry] {
        if type.rawValue.starts(with: "team") {
            let format: String
            switch type {
            case .teamTest: format = "Test"
            case .teamODI: format = "ODI"
            case .teamT20I: format = "T20I"
            default: format = "Test"
            }
            
            let response: PostgrestResponse<[DBTeamRanking]> = try await client
                .from("team_rankings")
                .select("*, teams(*)")
                .eq("format", value: format)
                .order("position", ascending: true)
                .limit(limit)
                .execute()
                
            var entries: [RankingEntry] = []
            for rank in response.value {
                let teamName = rank.team?.name ?? "TBA"
                let logoUrl = rank.team?.logo ?? rank.team?.teamFlag
                let logoData: Data? = if let url = logoUrl { await fetchImageData(url: url) } else { nil }
                
                entries.append(RankingEntry(
                    rank: rank.position ?? 0,
                    name: teamName,
                    logoData: logoData,
                    rating: rank.rating != nil ? "\(Int(rank.rating!))" : nil,
                    isPlayer: false
                ))
            }
            return entries
        } else {
            let format: String
            let category: String
            
            switch type {
            case .playerTestBatting: format = "Test"; category = "Batting"
            case .playerTestBowling: format = "Test"; category = "Bowling"
            case .playerTestAllRounder: format = "Test"; category = "AllRounder"
            case .playerODIBatting: format = "ODI"; category = "Batting"
            case .playerODIBowling: format = "ODI"; category = "Bowling"
            case .playerODIAllRounder: format = "ODI"; category = "AllRounder"
            case .playerT20IBatting: format = "T20I"; category = "Batting"
            case .playerT20IBowling: format = "T20I"; category = "Bowling"
            case .playerT20IAllRounder: format = "T20I"; category = "AllRounder"
            default: format = "Test"; category = "Batting"
            }
            
            let response: PostgrestResponse<[DBPlayerRanking]> = try await client
                .from("player_rankings")
                .select("*, players(*)")
                .eq("format", value: format)
                .eq("category", value: category)
                .order("position", ascending: true)
                .limit(limit)
                .execute()
                
            var entries: [RankingEntry] = []
            for rank in response.value {
                let playerName = rank.player?.name ?? "TBA"
                let photoUrl = rank.player?.photo
                let photoData: Data? = if let url = photoUrl { await fetchImageData(url: url) } else { nil }
                
                entries.append(RankingEntry(
                    rank: rank.position ?? 0,
                    name: playerName,
                    logoData: photoData,
                    rating: rank.rating != nil ? "\(Int(rank.rating!))" : nil,
                    isPlayer: true
                ))
            }
            return entries
        }
    }
    
    private func fetchImageData(url: String) async -> Data? {
        guard let url = URL(string: url) else { return nil }
        return try? await URLSession.shared.data(from: url).0
    }
}

struct RankingEntry: Codable {
    let rank: Int
    let name: String
    let logoData: Data?
    let rating: String?
    let isPlayer: Bool
}

// Minimal models needed for fetching
struct MatchInfo: Codable {
    let id: Int
    let matchId: Int
    let matchName: String?
    let startTimeString: String?
    let team1Id: Int?
    let team2Id: Int?
    let venue: String?
    
    var startTime: Date? {
        guard let dateString = startTimeString else { return nil }
        return PostgresDateFormatter.date(from: dateString)
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case matchId = "match_id"
        case matchName = "match_type" // In upcoming_matches it's match_type
        case startTimeString = "start_time"
        case team1Id = "team1_id"
        case team2Id = "team2_id"
        case venue
    }
}

struct DBPreviousMatch: Codable {
    let id: Int
    let matchId: Int
    let winnerId: Int?
    let matchType: String?
    let startTimeString: String?
    let team1Id: Int?
    let team2Id: Int?
    let venueId: Int?
    let team1Runs: Int?
    let team2Runs: Int?
    let venueObj: WidgetVenue?
    
    var venueName: String? { venueObj?.name }
    
    var startTime: Date? {
        guard let dateString = startTimeString else { return nil }
        return PostgresDateFormatter.date(from: dateString)
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case matchId = "match_id"
        case winnerId = "winner"
        case matchType = "match_type"
        case startTimeString = "start_time"
        case team1Id = "team1_id"
        case team2Id = "team2_id"
        case venueId = "venue"
        case venueObj = "venues"
        case team1Runs = "team1_runs"
        case team2Runs = "team2_runs"
    }
}

struct WidgetVenue: Codable {
    let name: String
}

struct DBPlayer: Codable {
    let id: Int
    let name: String
    let nationalTeamId: Int?
    let photo: String?
    let matchesPlayed: Int?
    let wickets: Int?
    let average: Double?
    let strikeRate: Double?
    
    enum CodingKeys: String, CodingKey {
        case id, name, photo, average, wickets
        case nationalTeamId = "national_team_id"
        case matchesPlayed = "matches_played"
        case strikeRate = "strike_rate"
    }
}

struct DBPlayerCareer: Codable {
    let playerId: Int
    let type: String
    let matches: Int
    let runsScored: Int
    let average: Double
    let hundreds: Int
    let strikeRate: Double
    
    enum CodingKeys: String, CodingKey {
        case type, matches, average, hundreds
        case playerId = "player_id"
        case runsScored = "runs_scored"
        case strikeRate = "strike_rate"
    }
}


struct DBNationalTeamDetail: Codable {
    let teamId: Int
    let currentCaptainPlayerId: Int?
    let currentCoach: String?

    enum CodingKeys: String, CodingKey {
        case teamId = "team_id"
        case currentCaptainPlayerId = "current_captain_player_id"
        case currentCoach = "current_coach"
    }
}

struct DBTeamRanking: Codable {
    let id: UUID
    let format: String?
    let position: Int?
    let rating: Double?
    let teamId: Int?
    let team: Team?
    
    enum CodingKeys: String, CodingKey {
        case id, format, position, rating
        case teamId = "team_id"
        case team = "teams"
    }
}

struct DBPlayerRanking: Codable {
    let id: Int
    let playerId: Int?
    let format: String?
    let category: String?
    let position: Int?
    let rating: Double?
    let player: DBPlayer?
    
    enum CodingKeys: String, CodingKey {
        case id, format, category, position, rating
        case playerId = "player_id"
        case player = "players"
    }
}

