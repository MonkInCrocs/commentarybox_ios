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
        HStack(spacing: 12) {
            ForEach(MatchFormat.allCases) { format in
                Button {
                    selectedFormat = format
                } label: {
                    Text(format.rawValue)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedFormat == format
                            ? Color.white.opacity(0.15)
                            : Color.white.opacity(0.06)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }
}
