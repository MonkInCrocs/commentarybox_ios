import SwiftUI
import WidgetKit
import ActivityKit

struct Attr: ActivityAttributes {
    public struct ContentState: Codable, Hashable {}
}

@available(iOS 16.1, *)
struct TestLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: Attr.self) { context in
            Text("LockScreen")
        } dynamicIsland: { context in
             DynamicIsland {
                 DynamicIslandExpandedRegion(.center) { Text("Center") }
             } compactLeading: {
                 Text("L")
             } compactTrailing: {
                 Text("R")
             } minimal: {
                 Text("M")
             }
        }
        .supplementalActivityFamilies([.small])
    }
}
