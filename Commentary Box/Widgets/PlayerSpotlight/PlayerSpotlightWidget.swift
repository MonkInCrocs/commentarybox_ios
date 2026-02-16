import WidgetKit
import SwiftUI
import AppIntents

struct PlayerSpotlightProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> PlayerSpotlightEntry {
        PlayerSpotlightEntry(date: Date(), data: .placeholder)
    }

    func snapshot(for configuration: SelectPlayerIntent, in context: Context) async -> PlayerSpotlightEntry {
        // Try to fetch real data for the snapshot if possible
        let playerSelectionId = configuration.player?.id
        let idInt = playerSelectionId != nil ? Int(playerSelectionId!) : nil
        
        let data = (try? await SupabaseWidgetManager.shared.fetchPlayerSpotlight(playerId: idInt)) ?? PlayerSpotlightData.placeholder
        return PlayerSpotlightEntry(date: Date(), data: data)
    }

    func timeline(for configuration: SelectPlayerIntent, in context: Context) async -> Timeline<PlayerSpotlightEntry> {
        let playerSelectionId = configuration.player?.id
        let idInt = playerSelectionId != nil ? Int(playerSelectionId!) : nil
        
        print("DEBUG: Player Spotlight fetching for ID: \(String(describing: idInt))")
        
        let data = (try? await SupabaseWidgetManager.shared.fetchPlayerSpotlight(playerId: idInt)) ?? PlayerSpotlightData.placeholder
        let entry = PlayerSpotlightEntry(date: Date(), data: data)
        
        // Update every 4 hours for player spotlight
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 4, to: Date()) ?? Date().addingTimeInterval(3600 * 4)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        return timeline
    }
}

struct PlayerSpotlightEntry: TimelineEntry {
    let date: Date
    let data: PlayerSpotlightData
}

struct PlayerSpotlightWidgetEntryView : View {
    @Environment(\.widgetFamily) var family
    var entry: PlayerSpotlightEntry

    var body: some View {
        PlayerSpotlightMediumView(data: entry.data)
    }
}

struct PlayerSpotlightWidget: Widget {
    let kind: String = "PlayerSpotlightWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectPlayerIntent.self, provider: PlayerSpotlightProvider()) { entry in
            PlayerSpotlightWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Player Spotlight")
        .description("Features a top player with their career statistics.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}
