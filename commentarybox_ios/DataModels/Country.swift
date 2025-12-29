import Foundation

struct Country: Codable, Identifiable {
    let id: Int
    let continentId: Int?
    let name: String
    let imagePath: String?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case continentId = "continent_id"
        case name
        case imagePath = "image_path"
        case updatedAt = "updated_at"
    }
}
