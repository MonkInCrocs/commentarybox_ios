import Foundation

struct Rule: Codable, Identifiable {
    let id: UUID
    let title: String?
    let description: String?
}

extension Rule {
    static let dummy = Rule(
        id: UUID(),
        title: "LBW Rule",
        description: "A batsman can be out LBW if the ball is going to hit the wickets and certain conditions are met."
    )
}
