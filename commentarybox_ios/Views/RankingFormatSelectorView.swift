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
        HStack(spacing: 12) {
            ForEach(options) { option in
                Button {
                    selectedFormat = option
                } label: {
                    Text(option.rawValue)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedFormat.id == option.id
                            ? Color.white.opacity(0.15)
                            : Color.white.opacity(0.06)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }
}

#Preview {
    StatefulPreviewWrapper(RankingMatchFormat.test) { binding in
        RankingFormatSelectorView(selectedFormat: binding)
            .padding()
            .background(Color.black)
            .environment(\.colorScheme, .dark)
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
