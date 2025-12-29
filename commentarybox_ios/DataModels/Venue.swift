import Foundation

struct Venue: Codable, Identifiable {
    let id: Int
    let countryId: Int?
    let name: String
    let city: String?
    let imagePath: String?
    let capacity: Int?
    let floodlight: Bool?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case countryId = "country_id"
        case name
        case city
        case imagePath = "image_path"
        case capacity
        case floodlight
        case updatedAt = "updated_at"
    }
}
