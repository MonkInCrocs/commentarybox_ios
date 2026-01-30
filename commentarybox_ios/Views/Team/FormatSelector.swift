//
//  MatchFormat.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//

import SwiftUI

struct MatchFormatSelectorView: View {

    @Binding var selectedFormat: MatchFormat

    var body: some View {
        Picker("Match Format", selection: $selectedFormat) {
            ForEach(MatchFormat.allCases) { format in
                Text(format.rawValue).tag(format)
            }
        }
        .pickerStyle(.segmented)
        .tint(.appAccent)
        .frame(maxWidth: .infinity)
    }
}
