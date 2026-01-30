import Foundation

struct Venue: Codable, Identifiable {
    let id: UUID
    let name: String?
    let city: String?
    let capacity: Int?
    let famousMatches: String?
    let country: String?
    let description: String?
    let imageUrl: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case city
        case capacity
        case famousMatches = "famous_matches"
        case country
        case description
        case imageUrl = "image_url"
    }
}

extension Venue {
    static let dummy = Venue(
        id: UUID(),
        name: "Wankhede Stadium",
        city: "Mumbai",
        capacity: 33000,
        famousMatches: "2011 World Cup Final",
        country: "India",
        description: "Historic cricket stadium in Mumbai, known for hosting the 2011 World Cup Final",
        imageUrl: nil
    )
}
