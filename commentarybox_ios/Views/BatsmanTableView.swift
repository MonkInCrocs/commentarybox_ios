//
//  BatsmanTableView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct BatsmanTableView: View {

    let batsmen: [BatsmanStat]

    var body: some View {
        VStack(spacing: 12) {

            tableHeader(
                titles: ["Batsman", "R", "B", "4s", "6s", "S/R"]
            )

            ForEach(batsmen) { batsman in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(batsman.name)
                            .fontWeight(.semibold)
                        Spacer()
                        statRow(batsman)
                    }

                    Text(batsman.dismissal)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private func statRow(_ b: BatsmanStat) -> some View {
        HStack(spacing: 16) {
            Text("\(b.runs)")
            Text("\(b.balls)")
            Text("\(b.fours)")
            Text("\(b.sixes)")
            Text(b.strikeRate)
        }
        .font(.footnote)
        .frame(width: 200, alignment: .trailing)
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
