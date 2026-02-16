import WidgetKit
import AppIntents
import SwiftUI

struct PlayerEntity: AppEntity {
    let id: String // Changed to String for better system compatibility
    let name: String
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Player"
    static var defaultQuery = PlayerQuery()
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
}

struct PlayerQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [PlayerEntity] {
        let allPlayers = (try? await SupabaseWidgetManager.shared.fetchAllPlayers()) ?? []
        return allPlayers
            .filter { identifiers.contains("\(String(describing: $0.id))") }
            .map { PlayerEntity(id: "\(String(describing: $0.id))", name: $0.name) }
    }
    
    func suggestedEntities() async throws -> [PlayerEntity] {
        let allPlayers = (try? await SupabaseWidgetManager.shared.fetchAllPlayers()) ?? []
        return allPlayers.map { PlayerEntity(id: "\(String(describing: $0.id))", name: $0.name) }
    }
    
    func defaultResult() async -> PlayerEntity? {
        try? await suggestedEntities().first
    }
}

struct SelectPlayerIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Player"
    static var description = IntentDescription("Choose a player to feature in the spotlight.")

    @Parameter(title: "Player")
    var player: PlayerEntity?
}
