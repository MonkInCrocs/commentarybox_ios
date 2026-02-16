import WidgetKit
import SwiftUI

struct UpcomingMatchesProvider: TimelineProvider {
    func placeholder(in context: Context) -> UpcomingMatchEntry {
        UpcomingMatchEntry(date: Date(), data: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (UpcomingMatchEntry) -> ()) {
        let entry = UpcomingMatchEntry(date: Date(), data: .placeholder)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UpcomingMatchEntry>) -> ()) {
        Task {
            let matches = (try? await SupabaseWidgetManager.shared.fetchUpcomingMatches(limit: 3)) ?? UpcomingMatchesData.placeholder.matches
            let data = UpcomingMatchesData(matches: matches)
            let entry = UpcomingMatchEntry(date: Date(), data: data)
            
            let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date().addingTimeInterval(3600)
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
        }
    }
}

struct UpcomingMatchEntry: TimelineEntry {
    let date: Date
    let data: UpcomingMatchesData
}

struct UpcomingMatchesWidgetEntryView : View {
    @Environment(\.widgetFamily) var family
    var entry: UpcomingMatchEntry

    var body: some View {
        switch family {
        case .systemSmall:
            if let firstMatch = entry.data.matches.first {
                UpcomingMatchSmallView(match: firstMatch)
            } else {
                Text("No upcoming matches")
            }
        case .systemLarge:
            UpcomingMatchLargeView(data: entry.data)
        case .accessoryInline:
            if let firstMatch = entry.data.matches.first {
                UpcomingMatchInlineView(match: firstMatch)
            } else {
                Text("No matches")
            }
        case .accessoryRectangular:
            if let firstMatch = entry.data.matches.first {
                UpcomingMatchRectangularView(match: firstMatch)
            } else {
                Text("No matches")
            }
        default:
            UpcomingMatchSmallView(match: entry.data.matches.first ?? UpcomingMatch.placeholder)
        }
    }
}

struct UpcomingMatchesWidget: Widget {
    let kind: String = "UpcomingMatchesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: UpcomingMatchesProvider()) { entry in
            UpcomingMatchesWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Upcoming Matches")
        .description("Shows the next 3 upcoming matches.")
        .supportedFamilies([.systemSmall, .systemLarge, .accessoryInline, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}
