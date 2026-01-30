import Foundation

// MARK: - Match Info
struct MatchInfo: Codable, Identifiable {
    let id: UUID
    let matchName: String?
    let series: String?
    let venue: String?
    let toss: String?
    let umpires: String?
    let referees: String?
    let team1Id: UUID?
    let team2Id: UUID?
    let startTimeString: String?
    let matchType: String?

    var startTime: Date? {
        guard let dateString = startTimeString else { return nil }
        return PostgresDateFormatter.date(from: dateString)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case matchName = "match_name"
        case series
        case venue
        case toss
        case umpires
        case referees
        case team1Id = "team1_id"
        case team2Id = "team2_id"
        case startTimeString = "start_time"
        case matchType = "match_type"
    }
}

// Helper for non-standard Postgres date formats if ISO8601 fails
struct PostgresDateFormatter {
    static let full: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ssZ"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
    
    static let fractional: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSSSSSZ" // Handle Postgres fractional seconds
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
    
    static let short: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
    
    static func date(from string: String) -> Date? {
        let normalized = string.replacingOccurrences(of: " ", with: "T")
        return ISO8601DateFormatter().date(from: normalized) ?? 
               full.date(from: normalized) ?? 
               fractional.date(from: normalized) ??
               short.date(from: normalized)
    }
}

// MARK: - Match Details (Live/Previous)
struct BattingStat: Codable, Identifiable {
    let id: UUID
    let matchId: UUID?
    let teamId: UUID?
    let playerId: UUID?
    let status: String? 
    let runs: Int?
    let balls: Int?
    let fours: Int?
    let sixes: Int?
    let strikeRate: Double?
    let player: Player?

    enum CodingKeys: String, CodingKey {
        case id, status, runs, balls, fours, sixes
        case matchId = "match_id"
        case teamId = "team_id"
        case playerId = "player_id"
        case strikeRate = "strike_rate"
        case player = "players"
    }
}

struct BowlingStat: Codable, Identifiable {
    let id: UUID
    let matchId: UUID?
    let teamId: UUID?
    let playerId: UUID?
    let overs: Double?
    let maidens: Int?
    let runs: Int?
    let wickets: Int?
    let nb: Int?
    let wd: Int?
    let eco: Double?
    let player: Player?

    enum CodingKeys: String, CodingKey {
        case id, overs, maidens, runs, wickets, nb, wd, eco
        case matchId = "match_id"
        case teamId = "team_id"
        case playerId = "player_id"
        case player = "players"
    }
}

struct Wicket: Codable, Identifiable {
    let id: UUID
    let matchId: UUID?
    let teamId: UUID?
    let playerId: UUID?
    let score: Int?
    let over: Double?
    let player: Player?

    enum CodingKeys: String, CodingKey {
        case id, score, over
        case matchId = "match_id"
        case teamId = "team_id"
        case playerId = "player_id"
        case player = "players"
    }
}

struct Powerplay: Codable, Identifiable {
    let id: UUID
    let matchId: UUID?
    let teamId: UUID?
    let status: String?
    let over: Double?
    let runs: Int?

    enum CodingKeys: String, CodingKey {
        case id, status, over, runs
        case matchId = "match_id"
        case teamId = "team_id"
    }
}

struct Partnership: Codable, Identifiable {
    let id: UUID
    let matchId: UUID?
    let teamId: UUID?
    let player1Id: UUID?
    let player2Id: UUID?
    let over: Double?
    let player1: Player?
    let player2: Player?

    enum CodingKeys: String, CodingKey {
        case id, over
        case matchId = "match_id"
        case teamId = "team_id"
        case player1Id = "player1_id"
        case player2Id = "player2_id"
        case player1 = "player1"
        case player2 = "player2"
    }
}

// MARK: - Database Models
struct DBLiveMatch: Codable, Identifiable {
    let id: UUID
    let matchId: UUID?
    let team1Id: UUID?
    let team2Id: UUID?
    let matchType: String?
    let startTimeString: String?
    let venue: String?
    let toss: String?
    let status: String?
    let lastUpdatedString: String?

    var startTime: Date? {
        guard let dateString = startTimeString else { return nil }
        return PostgresDateFormatter.date(from: dateString)
    }

    enum CodingKeys: String, CodingKey {
        case id, venue, toss, status
        case matchId = "match_id"
        case team1Id = "team1_id"
        case Team1Id = "Team1_id" // Support capital T
        case team2Id = "team2_id"
        case Team2Id = "Team2_id" // Support capital T
        case matchType = "match_type"
        case startTimeString = "start_time"
        case lastUpdatedString = "last_updated"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        matchId = try container.decodeIfPresent(UUID.self, forKey: .matchId)
        team1Id = try container.decodeIfPresent(UUID.self, forKey: .team1Id) ?? container.decodeIfPresent(UUID.self, forKey: .Team1Id)
        team2Id = try container.decodeIfPresent(UUID.self, forKey: .team2Id) ?? container.decodeIfPresent(UUID.self, forKey: .Team2Id)
        matchType = try container.decodeIfPresent(String.self, forKey: .matchType)
        startTimeString = try container.decodeIfPresent(String.self, forKey: .startTimeString)
        venue = try container.decodeIfPresent(String.self, forKey: .venue)
        toss = try container.decodeIfPresent(String.self, forKey: .toss)
        status = try container.decodeIfPresent(String.self, forKey: .status)
        lastUpdatedString = try container.decodeIfPresent(String.self, forKey: .lastUpdatedString)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(matchId, forKey: .matchId)
        try container.encodeIfPresent(team1Id, forKey: .team1Id)
        try container.encodeIfPresent(team2Id, forKey: .team2Id)
        try container.encodeIfPresent(matchType, forKey: .matchType)
        try container.encodeIfPresent(startTimeString, forKey: .startTimeString)
        try container.encodeIfPresent(venue, forKey: .venue)
        try container.encodeIfPresent(toss, forKey: .toss)
        try container.encodeIfPresent(status, forKey: .status)
        try container.encodeIfPresent(lastUpdatedString, forKey: .lastUpdatedString)
    }

    // Default initializer for convenience
    init(id: UUID, matchId: UUID?, team1Id: UUID?, team2Id: UUID?, matchType: String?, startTimeString: String?, venue: String?, toss: String?, status: String?, lastUpdatedString: String?) {
        self.id = id
        self.matchId = matchId
        self.team1Id = team1Id
        self.team2Id = team2Id
        self.matchType = matchType
        self.startTimeString = startTimeString
        self.venue = venue
        self.toss = toss
        self.status = status
        self.lastUpdatedString = lastUpdatedString
    }
}

struct PreviousMatch: Codable, Identifiable {
    let id: UUID
    let matchId: UUID
    let team1Id: UUID?
    let team2Id: UUID?
    let matchType: String?
    let startTimeString: String?
    let venue: String?
    let toss: String?
    let winnerId: UUID?
    let finalScore: AnyCodable?
    let archivedAtString: String?

    var startTime: Date? {
        guard let dateString = startTimeString else { return nil }
        return PostgresDateFormatter.date(from: dateString)
    }

    enum CodingKeys: String, CodingKey {
        case id, venue, toss, winnerId = "winner", finalScore = "final_score"
        case matchId = "match_id"
        case team1Id = "team1_id"
        case team2Id = "team2_id"
        case matchType = "match_type"
        case startTimeString = "start_time"
        case archivedAtString = "archived_at"
    }
}

struct DBUpcomingMatch: Codable, Identifiable {
    let id: UUID
    let dateString: String?

    var date: Date? {
        guard let dateString = dateString else { return nil }
        return PostgresDateFormatter.date(from: dateString)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case dateString = "date"
    }
}

// MARK: - Robust Decoding Helpers
struct SafeJoin<T: Codable>: Codable {
    let items: [T]
    
    init(from decoder: Decoder) throws {
        let container = try? decoder.singleValueContainer()
        if let array = try? container?.decode([T].self) {
            self.items = array
        } else if let single = try? container?.decode(T.self) {
            self.items = [single]
        } else {
            self.items = []
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(items)
    }
}

// MARK: - Join Models
struct LiveMatchWithInfo: Codable {
    let id: UUID
    let matchId: UUID?
    let status: String?
    let matchInfo: SafeJoin<MatchInfo>?

    enum CodingKeys: String, CodingKey {
        case id, status
        case matchId = "match_id"
        case matchInfo = "match_info"
    }

    var liveMatch: DBLiveMatch {
        // Create DBLiveMatch with whatever we have, filling defaults for missing fields
        // that are now handled by match_info if the join succeeds
        DBLiveMatch(
            id: id,
            matchId: matchId,
            team1Id: matchInfo?.items.first?.team1Id,
            team2Id: matchInfo?.items.first?.team2Id,
            matchType: matchInfo?.items.first?.matchType,
            startTimeString: matchInfo?.items.first?.startTimeString,
            venue: matchInfo?.items.first?.venue,
            toss: matchInfo?.items.first?.toss,
            status: status ?? "LIVE",
            lastUpdatedString: nil
        )
    }
}

struct UpcomingMatchWithInfo: Codable {
    let id: UUID
    let dateString: String?
    let matchInfo: SafeJoin<MatchInfo>?

    enum CodingKeys: String, CodingKey {
        case id, matchInfo = "match_info"
        case dateString = "date"
    }

    var upcomingMatch: DBUpcomingMatch {
        DBUpcomingMatch(id: id, dateString: dateString)
    }
}

struct PreviousMatchWithInfo: Codable {
    let id: UUID
    let matchId: UUID
    let team1Id: UUID?
    let team2Id: UUID?
    let matchType: String?
    let startTimeString: String?
    let venue: String?
    let toss: String?
    let winnerId: UUID?
    let finalScore: AnyCodable?
    let archivedAtString: String?
    let matchInfo: SafeJoin<MatchInfo>?

    enum CodingKeys: String, CodingKey {
        case id, venue, toss, winnerId = "winner", finalScore = "final_score", matchInfo = "match_info"
        case matchId = "match_id"
        case team1Id = "team1_id"
        case team2Id = "team2_id"
        case matchType = "match_type"
        case startTimeString = "start_time"
        case archivedAtString = "archived_at"
    }

    var previousMatch: PreviousMatch {
        PreviousMatch(id: id, matchId: matchId, team1Id: team1Id, team2Id: team2Id, matchType: matchType, startTimeString: startTimeString, venue: venue, toss: toss, winnerId: winnerId, finalScore: finalScore, archivedAtString: archivedAtString)
    }
}

struct DetailedMatchData {
    let info: MatchInfo
    let batting: [BattingStat]
    let bowling: [BowlingStat]
    let wickets: [Wicket]
    let powerplays: [Powerplay]
    let partnerships: [Partnership]
}

struct AnyCodable: Codable {
    let value: Any
    init(_ value: Any) { self.value = value }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let x = try? container.decode(Bool.self) { value = x }
        else if let x = try? container.decode(Int.self) { value = x }
        else if let x = try? container.decode(Double.self) { value = x }
        else if let x = try? container.decode(String.self) { value = x }
        else if let x = try? container.decode([String: AnyCodable].self) { value = x.mapValues { $0.value } }
        else if let x = try? container.decode([AnyCodable].self) { value = x.map { $0.value } }
        else { throw DecodingError.typeMismatch(AnyCodable.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Wrong type for AnyCodable")) }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let x = value as? Bool { try container.encode(x) }
        else if let x = value as? Int { try container.encode(x) }
        else if let x = value as? Double { try container.encode(x) }
        else if let x = value as? String { try container.encode(x) }
        else if let x = value as? [String: Any] { try container.encode(x.mapValues { AnyCodable($0) }) }
        else if let x = value as? [Any] { try container.encode(x.map { AnyCodable($0) }) }
        else { try container.encodeNil() }
    }
}

// MARK: - Dummies
extension MatchInfo {
    static let dummy = MatchInfo(id: UUID(), matchName: "1st ODI", series: "Australia tour of India", venue: "Wankhede Stadium", toss: "India won the toss", umpires: "Umpire", referees: "Referee", team1Id: UUID(), team2Id: UUID(), startTimeString: "2026-01-26T14:30:00Z", matchType: "ODI")
}

extension DBLiveMatch {
    static let dummy = DBLiveMatch(id: UUID(), matchId: UUID(), team1Id: UUID(), team2Id: UUID(), matchType: "ODI", startTimeString: "2026-01-26T14:30:00Z", venue: "Wankhede Stadium", toss: "India won the toss", status: "LIVE", lastUpdatedString: "2026-01-26T15:30:00Z")
}
