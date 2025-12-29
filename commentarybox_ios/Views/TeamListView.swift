//
//  TeamListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//

import SwiftUI

struct TeamListView: View {

    let teams: [Team]
    let format: MatchFormat

    var body: some View {
        VStack(spacing: 12) {
            ForEach(teams) { team in
                NavigationLink {
                    PlayerListView(team: team, format: format)
                } label: {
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
                            Image(systemName: team.logo)
                                .font(.title2)
                                .foregroundColor(team.color)

                            Text(team.name)
                                .font(.title3)
                                .fontWeight(.semibold)

                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                    .frame(height: 75)
                    .background(.thickMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
            }
        }
    }
}
