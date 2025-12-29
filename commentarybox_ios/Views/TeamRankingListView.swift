//
//  TeamRankingListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct TeamRankingListView: View {

    let teams: [AvoidConflictTeam]
    let format: RankingMatchFormat

    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(teams.enumerated()), id: \.element.id) { index, team in
                HStack(spacing: 16) {
                    Text("\(index + 1)")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .frame(width: 30)

                    Image(systemName: team.logo)
                        .font(.title3)
                        .foregroundColor(team.color)
                        .frame(width: 30)

                    Text(team.name)
                        .font(.headline)

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("124")
                            .font(.headline)
                        Text("points")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .background(.thickMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
}
