import WidgetKit
import SwiftUI
import AppIntents

struct ICCRankingEntry: TimelineEntry {
    let date: Date
    let rankings: [RankingEntry]
    let title: String
    let configuration: ICCRankingIntent
}

struct ICCRankingProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ICCRankingEntry {
        ICCRankingEntry(
            date: Date(),
            rankings: [
                RankingEntry(rank: 1, name: "India", logoData: nil, rating: "120", isPlayer: false),
                RankingEntry(rank: 2, name: "Australia", logoData: nil, rating: "115", isPlayer: false),
                RankingEntry(rank: 3, name: "England", logoData: nil, rating: "110", isPlayer: false)
            ],
            title: "Team Test",
            configuration: ICCRankingIntent()
        )
    }

    func snapshot(for configuration: ICCRankingIntent, in context: Context) async -> ICCRankingEntry {
        let rankings = (try? await SupabaseWidgetManager.shared.fetchTopRankings(type: configuration.rankingType)) ?? []
        let displayTitle = RankingType.caseDisplayRepresentations[configuration.rankingType]?.title ?? "Rankings"
        
        return ICCRankingEntry(
            date: Date(),
            rankings: rankings,
            title: String(localized: displayTitle),
            configuration: configuration
        )
    }

    func timeline(for configuration: ICCRankingIntent, in context: Context) async -> Timeline<ICCRankingEntry> {
        let rankings = (try? await SupabaseWidgetManager.shared.fetchTopRankings(type: configuration.rankingType)) ?? []
        let displayTitle = RankingType.caseDisplayRepresentations[configuration.rankingType]?.title ?? "Rankings"
        
        let entry = ICCRankingEntry(
            date: Date(),
            rankings: rankings,
            title: String(localized: displayTitle),
            configuration: configuration
        )

        // Refresh every 6 hours as rankings don't change very often
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 6, to: Date()) ?? Date().addingTimeInterval(3600 * 6)
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }
}

struct ICCRankingWidget: Widget {
    let kind: String = "ICCRankingWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ICCRankingIntent.self, provider: ICCRankingProvider()) { entry in
            ICCRankingWidgetView(entry: entry)
        }
        .configurationDisplayName("ICC Rankings")
        .description("Display top 3 ICC rankings for teams and players.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}
