import Foundation

struct Fact: Codable, Identifiable {
    let id: UUID
    let fact: String?
    let type: String?
}

extension Fact {
    static let dummy = Fact(
        id: UUID(),
        fact: "Sachin Tendulkar has scored 100 international centuries.",
        type: "record"
    )
}
