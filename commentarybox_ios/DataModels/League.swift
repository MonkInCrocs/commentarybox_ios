import Foundation

struct League: Codable, Identifiable {
    let id: Int
    let seasonId: Int?
    let countryId: Int?
    let name: String
    let code: String?
    let imagePath: String?
    let type: String?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case seasonId = "season_id"
        case countryId = "country_id"
        case name
        case code
        case imagePath = "image_path"
        case type
        case updatedAt = "updated_at"
    }
}
