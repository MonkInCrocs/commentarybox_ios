//
//  TeamRankingListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct TeamRankingListView: View {

    let teams: [Team]
    let format: RankingMatchFormat

    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(teams.enumerated()), id: \.element.id) { index, team in
                ZStack {
                    LinearGradient(
                        colors: [
                            team.color.opacity(0.6),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )

                    HStack(spacing: 12) {

                        Text("#\(index + 1)")
                            .font(.title3)
                            .fontWeight(.bold)

                        Image(systemName: team.logo)
                            .font(.title2)
                            .foregroundColor(team.color)

                        Text(team.name)
                            .font(.title3)
                            .fontWeight(.semibold)

                        Spacer()

                        Text("124 pts")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                }
                .frame(height: 75)
                .background(.thickMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
}
