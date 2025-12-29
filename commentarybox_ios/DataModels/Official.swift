import Foundation

struct Official: Codable, Identifiable {
    let id: Int
    let countryId: Int?
    let firstname: String?
    let lastname: String?
    let fullname: String?
    let dateofbirth: String?
    let gender: String?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case countryId = "country_id"
        case firstname
        case lastname
        case fullname
        case dateofbirth
        case gender
        case updatedAt = "updated_at"
    }
}
