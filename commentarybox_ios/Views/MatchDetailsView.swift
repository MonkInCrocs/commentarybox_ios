//
//  MatchDetailsView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct MatchDetailsView: View {

    let match = MatchDummyData.match

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                MatchHeaderCard(match: match)

                BatsmanTableView(batsmen: match.batsmen)

                BowlerTableView(bowlers: match.bowlers)
            }
            .padding(.bottom, 30)
        }
        .navigationTitle("IND vs AUS")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        MatchDetailsView()
    }
}
