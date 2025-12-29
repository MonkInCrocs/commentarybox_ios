//
//  MatchStatusSelectorView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct MatchStatusSelectorView: View {

    @Binding var selectedStatus: MatchStatus

    var body: some View {
        HStack(spacing: 12) {
            ForEach(MatchStatus.allCases) { status in
                Button {
                    selectedStatus = status
                } label: {
                    Text(status.rawValue)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedStatus == status
                            ? Color.white.opacity(0.15)
                            : Color.white.opacity(0.06)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }
}
