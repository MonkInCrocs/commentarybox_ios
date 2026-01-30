//
//  RankingTypeSelectorView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct RankingTypeSelectorView<T: Identifiable & RawRepresentable & Hashable>: View where T.RawValue == String {

    let options: [T]
    @Binding var selected: T

    var body: some View {
        Picker("Ranking Type", selection: $selected) {
            ForEach(options) { option in
                Text(option.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                    .tag(option)
            }
        }
        .pickerStyle(.segmented)
        .tint(.appAccent)
        .frame(maxWidth: .infinity)
    }
}
