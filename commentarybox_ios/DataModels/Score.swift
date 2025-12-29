import Foundation

struct Score: Codable, Identifiable {
    let id: Int
    let name: String?
    let runs: Int?
    let four: Bool?
    let six: Bool?
    let bye: Int?
    let legBye: Int?
    let noball: Int?
    let noballRuns: Int?
    let isWicket: Bool?
    let ball: Bool?
    let outStatus: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case runs
        case four
        case six
        case bye
        case legBye = "leg_bye"
        case noball
        case noballRuns = "noball_runs"
        case isWicket = "is_wicket"
        case ball
        case outStatus = "out_status"
    }
}
