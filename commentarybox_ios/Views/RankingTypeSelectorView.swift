//
//  RankingTypeSelectorView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct RankingTypeSelectorView<T: Identifiable & RawRepresentable>: View where T.RawValue == String {

    let options: [T]
    @Binding var selected: T

    var body: some View {
        HStack(spacing: 12) {
            ForEach(options) { option in
                Button {
                    selected = option
                } label: {
                    Text(option.rawValue)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selected.id == option.id
                            ? Color.white.opacity(0.15)
                            : Color.white.opacity(0.06)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }
}
