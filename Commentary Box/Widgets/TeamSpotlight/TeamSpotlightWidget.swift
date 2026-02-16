import WidgetKit
import SwiftUI
import AppIntents

struct TeamSpotlightProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> TeamSpotlightEntry {
        TeamSpotlightEntry(date: Date(), data: .placeholder)
    }

    func snapshot(for configuration: SelectTeamIntent, in context: Context) async -> TeamSpotlightEntry {
        let teamId = configuration.team != nil ? Int(configuration.team!.id) : nil
        let data = (try? await SupabaseWidgetManager.shared.fetchTeamSpotlight(teamId: teamId)) ?? TeamSpotlightData.placeholder
        return TeamSpotlightEntry(date: Date(), data: data)
    }

    func timeline(for configuration: SelectTeamIntent, in context: Context) async -> Timeline<TeamSpotlightEntry> {
        let teamId = configuration.team != nil ? Int(configuration.team!.id) : nil
        let data = (try? await SupabaseWidgetManager.shared.fetchTeamSpotlight(teamId: teamId)) ?? TeamSpotlightData.placeholder
        let entry = TeamSpotlightEntry(date: Date(), data: data)
        
        // Update every 4 hours
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 4, to: Date()) ?? Date().addingTimeInterval(3600 * 4)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        return timeline
    }
}

struct TeamSpotlightEntry: TimelineEntry {
    let date: Date
    let data: TeamSpotlightData
}

struct TeamSpotlightWidgetEntryView : View {
    @Environment(\.widgetFamily) var family
    var entry: TeamSpotlightEntry

    var body: some View {
        switch family {
        case .systemMedium:
            TeamSpotlightMediumView(data: entry.data)
        case .systemLarge:
            TeamSpotlightLargeView(data: entry.data)
        default:
            TeamSpotlightMediumView(data: entry.data)
        }
    }
}

struct TeamSpotlightWidget: Widget {
    let kind: String = "TeamSpotlightWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectTeamIntent.self, provider: TeamSpotlightProvider()) { entry in
            TeamSpotlightWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Team Spotlight")
        .description("Features a team with their rankings and match schedule.")
        .supportedFamilies([.systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
