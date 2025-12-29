import Foundation

struct Team: Codable, Identifiable {
    let id: Int
    let name: String
    let code: String?
    let imagePath: String?
    let countryId: Int?
    let nationalTeam: Bool?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case code
        case imagePath = "image_path"
        case countryId = "country_id"
        case nationalTeam = "national_team"
        case updatedAt = "updated_at"
    }
}
