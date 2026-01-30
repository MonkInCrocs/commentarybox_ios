//
//  MiniChallenge.swift
//  commentarybox_ios
//
//  Created by Atharv on 28/01/26.
//

import Foundation

struct MiniChallenge: Identifiable, Codable {
    let id: UUID
    let questionId: String
    let question: String
    let correctAnswer: String
    let optionB: String
    let optionC: String
    let optionD: String
    let category: String?
    let createdAt: Date?
    let updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case questionId = "question_id"
        case question
        case correctAnswer = "correct_answer"
        case optionB = "option_b"
        case optionC = "option_c"
        case optionD = "option_d"
        case category
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // All four options in order
    var allOptions: [String] {
        [correctAnswer, optionB, optionC, optionD]
    }
    
    // Shuffled options for display
    var shuffledOptions: [String] {
        allOptions.shuffled()
    }
}

// MARK: - Preview Helper
extension MiniChallenge {
    static var dummy: MiniChallenge {
        MiniChallenge(
            id: UUID(),
            questionId: "q1",
            question: "How many players are in a cricket team?",
            correctAnswer: "11",
            optionB: "10",
            optionC: "12",
            optionD: "13",
            category: "Rules",
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}
