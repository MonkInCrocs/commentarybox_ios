//
//  UserChallengeScore.swift
//  commentarybox_ios
//
//  Created by Atharv on 28/01/26.
//

import Foundation

struct UserChallengeScore: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let category: String
    let score: Int
    let createdAt: Date?
    let updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case category
        case score
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// Model for leaderboard entries
struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let userName: String
    let score: Int
    let rank: Int
}
