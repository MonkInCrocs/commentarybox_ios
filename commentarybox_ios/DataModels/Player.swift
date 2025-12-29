import Foundation

struct Player: Codable, Identifiable, Equatable {
    let id: Int
    let countryId: Int?
    let firstname: String?
    let lastname: String?
    let fullname: String?
    let imagePath: String?
    let dateofbirth: String?
    let gender: String?
    let battingstyle: String?
    let bowlingstyle: String?
    let positionId: Int?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case countryId = "country_id"
        case firstname
        case lastname
        case fullname
        case imagePath = "image_path"
        case dateofbirth
        case gender
        case battingstyle
        case bowlingstyle
        case positionId = "position_id"
        case updatedAt = "updated_at"
    }

    static func == (lhs: Player, rhs: Player) -> Bool {
        lhs.id == rhs.id
    }
}
