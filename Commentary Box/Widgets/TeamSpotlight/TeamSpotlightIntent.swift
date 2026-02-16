import WidgetKit
import AppIntents
import SwiftUI
import PostgREST
import Supabase

struct TeamEntity: AppEntity {
    let id: String
    let name: String
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Team"
    static var defaultQuery = TeamQuery()
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
}

struct TeamQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [TeamEntity] {
        let teamIds = identifiers.compactMap { Int($0) }
        if teamIds.isEmpty { return [] }
        
        let response: PostgrestResponse<[Team]> = try await SupabaseWidgetManager.shared.client
            .from("teams")
            .select()
            .in("id", values: teamIds)
            .execute()
            
        return response.value.map { TeamEntity(id: "\($0.id)", name: $0.name) }
    }
    
    func suggestedEntities() async throws -> [TeamEntity] {
        let allTeams = (try? await SupabaseWidgetManager.shared.fetchAllTeams()) ?? []
        return allTeams.map { TeamEntity(id: "\($0.id)", name: $0.name) }
    }
    
    func defaultResult() async -> TeamEntity? {
        try? await suggestedEntities().first
    }
}

struct SelectTeamIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Team"
    static var description = IntentDescription("Choose a team to feature in the spotlight.")

    @Parameter(title: "Team")
    var team: TeamEntity?
}
