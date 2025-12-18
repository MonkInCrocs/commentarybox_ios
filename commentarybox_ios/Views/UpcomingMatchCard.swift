//
//  NewMatchCard.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct UpcomingMatchCard: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(.ultraThinMaterial)
            .aspectRatio(16/9, contentMode: .fit)
            .frame(width: 300)
    }
}

#Preview {
    UpcomingMatchCard()
}
