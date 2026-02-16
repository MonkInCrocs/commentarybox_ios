import WidgetKit
import SwiftUI

struct CountdownProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CountdownEntry {
        CountdownEntry(date: Date(), configuration: ConfigurationAppIntent(), matchData: .placeholder)
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> CountdownEntry {
        let matchData = (try? await SupabaseWidgetManager.shared.fetchNextMatch()) ?? .placeholder
        return CountdownEntry(date: Date(), configuration: configuration, matchData: matchData)
    }
    
    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<CountdownEntry> {
        let currentDate = Date()
        let matchData = (try? await SupabaseWidgetManager.shared.fetchNextMatch()) ?? .placeholder
        
        var entries: [CountdownEntry] = []
        
        // Entry for current time
        entries.append(CountdownEntry(date: currentDate, configuration: configuration, matchData: matchData))
        
        // Generate entries for each day flip boundary
        // A "day flip" happens at the same time as the match start time, each day leading up to it.
        let calendar = Calendar.current
        let matchStartTime = matchData.startTime
        
        var nextBoundary = matchStartTime
        while nextBoundary > currentDate {
            if nextBoundary < currentDate.addingTimeInterval(3600 * 24 * 7) { // Max 7 days of entries
                if nextBoundary > currentDate {
                    entries.append(CountdownEntry(date: nextBoundary, configuration: configuration, matchData: matchData))
                }
            }
            // Move back 24 hours to find the previous boundary
            nextBoundary = calendar.date(byAdding: .day, value: -1, to: nextBoundary) ?? nextBoundary.addingTimeInterval(-86400)
        }
        
        // Sort entries by date and ensure they are unique (or close enough)
        let sortedEntries = entries.sorted(by: { $0.date < $1.date })
        
        // Refresh policy: at end of timeline or every hour as a safety measure
        let refreshDate = calendar.date(byAdding: .hour, value: 1, to: currentDate)!
        return Timeline(entries: sortedEntries, policy: .after(refreshDate))
    }
}

struct CountdownEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
    let matchData: CountdownMatchData
}

struct CountdownWidgetEntryView : View {
    @Environment(\.widgetFamily) var family
    var entry: CountdownProvider.Entry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallCountdownView(data: entry.matchData, entryDate: entry.date)
        default:
            SmallCountdownView(data: entry.matchData, entryDate: entry.date)
        }
    }
}

struct CountdownWidget: Widget {
    let kind: String = "CountdownWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: CountdownProvider()) { entry in
            CountdownWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Match Countdown")
        .description("Countdown to the next upcoming match.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}
