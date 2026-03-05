import Foundation
import Supabase

class SupabaseWidgetManager {
    static let shared = SupabaseWidgetManager()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://vgcfmpmgfcdtorxcwbrv.supabase.co")!,
            supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZnY2ZtcG1nZmNkdG9yeGN3YnJ2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc2MTcyNjAsImV4cCI6MjA4MzE5MzI2MH0.36Af-cd6O3ZN6YiB_tgAXFbZMTqfuY-6Q-8eA3lu4to",
            options: SupabaseClientOptions(
                auth: .init(emitLocalSessionAsInitialSession: true)
            )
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
            .select("*, venues:venues(name), team1:teams!team1_id(name, team_code, logo, team_flag), team2:teams!team2_id(name, team_code, logo, team_flag)")
            .order("start_time", ascending: true)
            .limit(limit)
            .execute()
        
        var upcomingMatches: [UpcomingMatch] = []
        
        for info in response.value {
            let team1Name = info.team1?.teamCode ?? info.team1?.name ?? "Team 1"
            let team1LogoUrl = info.team1?.logo ?? info.team1?.teamFlag
            let team1LogoData: Data? = if let url = team1LogoUrl { await fetchImageData(url: url) } else { nil }
            
            let team2Name = info.team2?.teamCode ?? info.team2?.name ?? "Team 2"
            let team2LogoUrl = info.team2?.logo ?? info.team2?.teamFlag
            let team2LogoData: Data? = if let url = team2LogoUrl { await fetchImageData(url: url) } else { nil }
            
            let matchNameString = (team1Name != "Team 1" && team2Name != "Team 2") ? "\(team1Name) VS \(team2Name)" : (info.matchName ?? "UPCOMING MATCH")
            
            let match = UpcomingMatch(
                team1Name: team1Name,
                team1LogoData: team1LogoData,
                team2Name: team2Name,
                team2LogoData: team2LogoData,
                startTime: info.startTime ?? Date().addingTimeInterval(3600),
                matchName: matchNameString,
                venueName: info.venue?.name ?? "TBA"
            )
            upcomingMatches.append(match)
        }
        
        return upcomingMatches
    }
    

    func fetchAllTeams() async throws -> [Team] {
        let response: PostgrestResponse<[Team]> = try await client
            .from("teams")
            .select()
            .order("name", ascending: true)
            .execute()
        return response.value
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
        let response: PostgrestResponse<[DBPreviousMatch]> = try await client
            .from("previous_matches")
            .select("*, venues:venues(name), team1:teams!team1_id(name, team_code, logo, team_flag), team2:teams!team2_id(name, team_code, logo, team_flag), winner_team:teams!winner(name, team_code)")
            .order("archived_at", ascending: false)
            .limit(limit)
            .execute()
        
        var matches: [PreviousWidgetMatch] = []
        
        for dbMatch in response.value {
            let team1Name = dbMatch.team1?.teamCode ?? dbMatch.team1?.name ?? "Team 1"
            let team1LogoUrl = dbMatch.team1?.logo ?? dbMatch.team1?.teamFlag
            let team1LogoData: Data? = if let url = team1LogoUrl { await fetchImageData(url: url) } else { nil }
            
            let team2Name = dbMatch.team2?.teamCode ?? dbMatch.team2?.name ?? "Team 2"
            let team2LogoUrl = dbMatch.team2?.logo ?? dbMatch.team2?.teamFlag
            let team2LogoData: Data? = if let url = team2LogoUrl { await fetchImageData(url: url) } else { nil }
            
            let winnerName = dbMatch.winnerTeam?.teamCode ?? dbMatch.winnerTeam?.name ?? ""
            let resultString = winnerName.isEmpty ? "Result Pending" : "Winner: \(winnerName)"
            
            let match = PreviousWidgetMatch(
                team1Name: team1Name,
                team1LogoData: team1LogoData,
                team1Score: "\(dbMatch.team1Runs ?? 0)/\(dbMatch.team1Wickets ?? 0)\(dbMatch.team1Overs != nil ? " (\(String(format: "%.1f", dbMatch.team1Overs!)))" : "")",
                team2Name: team2Name,
                team2LogoData: team2LogoData,
                team2Score: "\(dbMatch.team2Runs ?? 0)/\(dbMatch.team2Wickets ?? 0)\(dbMatch.team2Overs != nil ? " (\(String(format: "%.1f", dbMatch.team2Overs!)))" : "")",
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
            case .teamTest: format = "TEST"
            case .teamODI: format = "ODI"
            case .teamT20I: format = "T20I"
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
            // Player ranking types are currently disabled
            return []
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
    let venueId: Int?
    let status: String?
    let live: Bool?
    let venue: WidgetVenue?
    let team1: WidgetTeam?
    let team2: WidgetTeam?
    
    var startTime: Date? {
        guard let dateString = startTimeString else { return nil }
        return PostgresDateFormatter.date(from: dateString)
    }
    
    enum CodingKeys: String, CodingKey {
        case id, status, live
        case matchId = "match_id"
        case matchName = "match_type"
        case startTimeString = "start_time"
        case team1Id = "team1_id"
        case team2Id = "team2_id"
        case venueId = "venue"
        case venue = "venues"
        case team1 = "team1"
        case team2 = "team2"
    }
}

struct WidgetTeam: Codable {
    let name: String?
    let teamCode: String?
    let logo: String?
    let teamFlag: String?
    
    enum CodingKeys: String, CodingKey {
        case name, logo
        case teamCode = "team_code"
        case teamFlag = "team_flag"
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
    let team1Wickets: Int?
    let team2Wickets: Int?
    let team1Overs: Double?
    let team2Overs: Double?
    let tosswonId: Int?
    let archivedAtString: String?
    let venueObj: WidgetVenue?
    let team1: WidgetTeam?
    let team2: WidgetTeam?
    let winnerTeam: WidgetTeam?
    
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
        case team1Wickets = "team1_wickets"
        case team2Wickets = "team2_wickets"
        case team1Overs = "team1_overs"
        case team2Overs = "team2_overs"
        case tosswonId = "tosswon_id"
        case archivedAtString = "archived_at"
        case team1 = "team1"
        case team2 = "team2"
        case winnerTeam = "winner_team"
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




struct DBTeamRanking: Codable {
    let id: Int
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

