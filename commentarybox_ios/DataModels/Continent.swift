import Foundation

struct Continent: Codable, Identifiable {
    let id: Int
    let name: String
    let updated_at: Date?
}
