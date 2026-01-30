//
//  RankingFormatSelectorView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct RankingFormatSelectorView: View {

    @Binding var selectedFormat: RankingMatchFormat

    private let options: [RankingMatchFormat] = RankingMatchFormat.allCases

    var body: some View {
        Picker("Ranking Format", selection: $selectedFormat) {
            ForEach(options) { option in
                Text(option.rawValue).tag(option)
            }
        }
        .pickerStyle(.segmented)
        .tint(.appAccent)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    StatefulPreviewWrapper(RankingMatchFormat.test) { binding in
        RankingFormatSelectorView(selectedFormat: binding)
            .padding()
    }
}

/// Helper for previews with bindings
struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State var value: Value
    var content: (Binding<Value>) -> Content

    init(_ value: Value, content: @escaping (Binding<Value>) -> Content) {
        _value = State(wrappedValue: value)
        self.content = content
    }

    var body: some View {
        content($value)
    }
}
