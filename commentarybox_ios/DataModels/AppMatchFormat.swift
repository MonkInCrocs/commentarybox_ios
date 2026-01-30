import Foundation

enum MatchFormat: String, CaseIterable, Identifiable, Codable {
    case t20 = "T20I"
    case odi = "ODI"
    case test = "Test"
    case ipl = "IPL"

    var id: String { rawValue }
}
