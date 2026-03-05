import Foundation
import AppIntents

enum RankingType: String, AppEnum {
    case teamTest = "team_test"
    case teamODI = "team_odi"
    case teamT20I = "team_t20i"
    
//    case playerTestBatting = "player_test_batting"
//    case playerTestBowling = "player_test_bowling"
//    case playerTestAllRounder = "player_test_all_rounder"
//    
//    case playerODIBatting = "player_odi_batting"
//    case playerODIBowling = "player_odi_bowling"
//    case playerODIAllRounder = "player_odi_all_rounder"
//    
//    case playerT20IBatting = "player_t20i_batting"
//    case playerT20IBowling = "player_t20i_bowling"
//    case playerT20IAllRounder = "player_t20i_all_rounder"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Ranking Type"
    
    static var caseDisplayRepresentations: [RankingType: DisplayRepresentation] = [
        .teamTest: "Team Test",
        .teamODI: "Team ODI",
        .teamT20I: "Team T20I",
//        .playerTestBatting: "Player Test Batting",
//        .playerTestBowling: "Player Test Bowling",
//        .playerTestAllRounder: "Player Test All Rounder",
//        .playerODIBatting: "Player ODI Batting",
//        .playerODIBowling: "Player ODI Bowling",
//        .playerODIAllRounder: "Player ODI All Rounder",
//        .playerT20IBatting: "Player T20I Batting",
//        .playerT20IBowling: "Player T20I Bowling",
//        .playerT20IAllRounder: "Player T20I All Rounder"
    ]
}
