import Foundation

struct PlayerSpotlightData {
    let playerId: Int
    let name: String
    let teamName: String
    let teamFlagData: Data?
    let playerPhotoData: Data?
    let matches: String
    let wickets: String
    let average: String
    let strikeRate: String
}

extension PlayerSpotlightData {
    static let placeholder = PlayerSpotlightData(
        playerId: 1,
        name: "VIRAT KOHLI",
        teamName: "IND",
        teamFlagData: nil,
        playerPhotoData: nil,
        matches: "275",
        wickets: "4",
        average: "58.2",
        strikeRate: "92.4"
    )
}
