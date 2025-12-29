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
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selected.id == option.id
                            ? Color.blue.opacity(0.15)
                            : Color.secondary.opacity(0.08)
                        )
                        .foregroundStyle(
                            selected.id == option.id
                            ? Color.blue
                            : Color.primary
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
