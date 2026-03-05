import SwiftUI
import WidgetKit
import ActivityKit

@available(iOS 16.1, *)
struct TestView: View {
    @Environment(\.activityFamily) var family
    var body: some View {
        if family == .small {
            Text("Small")
        } else {
            Text("Medium")
        }
    }
}
