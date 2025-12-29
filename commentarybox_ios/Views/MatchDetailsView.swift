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

                VStack(alignment: .leading, spacing: 16) {
                    BatsmanTableView(batsmen: match.batsmen)
                    
                    VStack(spacing: 8) {
                        HStack {
                            Text("Extras")
                            Spacer()
                            Text("12 (b 4, lb 2, w 5, nb 1)")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        
                        Divider()
                        
                        HStack {
                            Text("Total")
                                .fontWeight(.bold)
                            Spacer()
                            Text("266/4 (45 Overs)")
                                .fontWeight(.bold)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    BowlerTableView(bowlers: match.bowlers)
                }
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
