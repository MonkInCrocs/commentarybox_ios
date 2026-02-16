import WidgetKit
import SwiftUI

struct PreviousMatchesProvider: TimelineProvider {
    func placeholder(in context: Context) -> PreviousMatchEntry {
        PreviousMatchEntry(date: Date(), data: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (PreviousMatchEntry) -> ()) {
        let entry = PreviousMatchEntry(date: Date(), data: .placeholder)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PreviousMatchEntry>) -> ()) {
        Task {
            let matches = (try? await SupabaseWidgetManager.shared.fetchPreviousMatches(limit: 3)) ?? PreviousMatchesWidgetData.placeholder.matches
            let data = PreviousMatchesWidgetData(matches: matches)
            let entry = PreviousMatchEntry(date: Date(), data: data)
            
            let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date().addingTimeInterval(3600)
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
        }
    }
}

struct PreviousMatchEntry: TimelineEntry {
    let date: Date
    let data: PreviousMatchesWidgetData
}

struct PreviousMatchesWidgetEntryView : View {
    @Environment(\.widgetFamily) var family
    var entry: PreviousMatchEntry

    var body: some View {
        switch family {
        case .systemSmall:
            if let firstMatch = entry.data.matches.first {
                PreviousMatchSmallView(match: firstMatch)
            } else {
                Text("No previous matches")
            }
        case .systemLarge:
            PreviousMatchLargeView(data: entry.data)
        default:
            PreviousMatchSmallView(match: entry.data.matches.first ?? PreviousWidgetMatch.placeholder)
        }
    }
}

struct PreviousMatchesWidget: Widget {
    let kind: String = "PreviousMatchesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PreviousMatchesProvider()) { entry in
            PreviousMatchesWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Previous Matches")
        .description("Shows the results of the last 3 matches.")
        .supportedFamilies([.systemSmall, .systemLarge])
        .contentMarginsDisabled()
    }
}
