import WidgetKit
import AppIntents

struct ICCRankingIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "ICC Ranking Configuration"
    static var description = IntentDescription("Select the type of ICC Ranking to display.")

    @Parameter(title: "Ranking Type", default: .teamTest)
    var rankingType: RankingType
}
