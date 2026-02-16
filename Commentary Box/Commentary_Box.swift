//
//  Commentary_Box.swift
//  Commentary Box
//
//  Created by Atharv  on 05/02/26.
//

import WidgetKit
import SwiftUI

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: ConfigurationAppIntent(), matchData: .placeholder)
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        let matchData = (try? await SupabaseWidgetManager.shared.fetchNextMatch()) ?? .placeholder
        return SimpleEntry(date: Date(), configuration: configuration, matchData: matchData)
    }
    
    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        let currentDate = Date()
        let matchData = (try? await SupabaseWidgetManager.shared.fetchNextMatch()) ?? .placeholder
        
        var entries: [SimpleEntry] = []
        
        // Entry for current time
        entries.append(SimpleEntry(date: currentDate, configuration: configuration, matchData: matchData))
        
        // Generate entries for each day flip boundary
        // A "day flip" happens at the same time as the match start time, each day leading up to it.
        let calendar = Calendar.current
        let matchStartTime = matchData.startTime
        
        var nextBoundary = matchStartTime
        while nextBoundary > currentDate {
            if nextBoundary < currentDate.addingTimeInterval(3600 * 24 * 7) { // Max 7 days of entries
                if nextBoundary > currentDate {
                    entries.append(SimpleEntry(date: nextBoundary, configuration: configuration, matchData: matchData))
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

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
    let matchData: CountdownMatchData
}

struct Commentary_BoxEntryView : View {
    @Environment(\.widgetFamily) var family
    var entry: Provider.Entry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallCountdownView(data: entry.matchData, entryDate: entry.date)
        default:
            SmallCountdownView(data: entry.matchData, entryDate: entry.date)
        }
    }
}

struct Commentary_Box: Widget {
    let kind: String = "Commentary_Box"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            Commentary_BoxEntryView(entry: entry)
                .containerBackground(.black, for: .widget)
        }
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

extension ConfigurationAppIntent {
    fileprivate static var smiley: ConfigurationAppIntent {
        let intent = ConfigurationAppIntent()
        intent.favoriteEmoji = "😀"
        return intent
    }
    
    fileprivate static var starEyes: ConfigurationAppIntent {
        let intent = ConfigurationAppIntent()
        intent.favoriteEmoji = "🤩"
        return intent
    }
}

#Preview(as: .systemSmall) {
    Commentary_Box()
} timeline: {
    SimpleEntry(date: .now, configuration: .smiley, matchData: .placeholder)
    SimpleEntry(date: .now, configuration: .starEyes, matchData: .placeholder)
}
