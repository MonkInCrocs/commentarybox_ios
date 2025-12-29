import Foundation

struct Position: Codable, Identifiable {
    let id: Int
    let name: String
    let updated_at: Date

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case updated_at
    }
}
