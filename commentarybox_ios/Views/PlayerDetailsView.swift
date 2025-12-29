//
//  PlayerDetailsView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct PlayerDetailsView: View {

    @State private var selectedFormat: MatchFormat = .t20

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                Text("Select Format")
                    .font(.title)
                    .fontWeight(.semibold)
                    .padding(.horizontal)

                MatchFormatSelectorView(
                    selectedFormat: $selectedFormat
                )
                .padding(.horizontal)

                TeamListView(
                    teams: DummyData.teams,
                    format: selectedFormat
                )
            }
            .padding(.vertical)
        }
        .navigationTitle("Player Details")
    }
}

#Preview {
    NavigationStack {
        PlayerDetailsView()
    }
}

