//
//  BowlerTableView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct BowlerTableView: View {

    let bowlers: [BowlerStat]

    var body: some View {
        VStack(spacing: 12) {

            tableHeader(
                titles: ["Bowler", "O", "M", "R", "W", "Eco."]
            )

            ForEach(bowlers) { bowler in
                HStack {
                    Text(bowler.name)
                        .fontWeight(.semibold)
                    Spacer()
                    HStack(spacing: 16) {
                        Text(bowler.overs)
                        Text("\(bowler.maidens)")
                        Text("\(bowler.runs)")
                        Text("\(bowler.wickets)")
                        Text(bowler.economy)
                    }
                    .font(.footnote)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private func tableHeader(titles: [String]) -> some View {
        HStack {
            Text(titles[0])
            Spacer()
            HStack(spacing: 16) {
                ForEach(titles.dropFirst(), id: \.self) {
                    Text($0)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}
