//
//  TournamentView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct TournamentView: View {

    @State private var selectedFormat: MatchFormat = .t20
    @State private var selectedStatus: MatchStatus = .live

    private var filteredMatches: [TournamentMatch] {
        TournamentDummyData.matches.filter {
            $0.format == selectedFormat &&
            $0.status == selectedStatus
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Match Format Selector
                    MatchFormatSelectorView(
                        selectedFormat: $selectedFormat
                    )

                    // Match Status Selector
                    MatchStatusSelectorView(
                        selectedStatus: $selectedStatus
                    )

                    // Match List
                    VStack(spacing: 12) {
                        ForEach(filteredMatches) { match in
                            HomePageButtonComponent(
                                title: match.title,
                                destination: destinationView(for: match)
                            )
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Tournaments")
        }
    }

    @ViewBuilder
    private func destinationView(for match: TournamentMatch) -> some View {
        if match.status == .upcoming {
            Text("Match not started yet")
                .font(.title3)
                .padding()
        } else {
            MatchDetailsView()
        }
    }
}


#Preview {
    TournamentView()
}
