//
//  MatchHeaderCard.swift
//  commentarybox_ios
//
//  Created by Atharv  on 29/12/25.
//

import SwiftUI

struct MatchHeaderCard: View {

    let match: MatchDetail

    var body: some View {
        ZStack {
            // Background removed, applied to ZStack

            VStack(alignment: .leading, spacing: 12) {

                HStack {
                    Text(match.teamName)
                        .font(.appTitle(size: 24))

                    Text(match.innings)
                        .font(.appCaption(size: 13))
                        .foregroundStyle(.secondary)

                    Spacer()

                    if match.isLive {
                        Text("LIVE")
                            .font(.appCaption(size: 11).weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red.opacity(0.1))
                            .foregroundStyle(.red)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }

                HStack(alignment: .bottom, spacing: 6) {
                    Text(match.score)
                        .font(.appNumber(size: 34))

                    Text(match.overs)
                        .font(.appNumber(size: 18))
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 4)
                }

                Text(match.statusText)
                    .font(.appBody(size: 13))
                    .foregroundStyle(.secondary)

                HStack {
                    VStack(alignment: .leading) {
                        Text("CRR")
                            .font(.appCaption(size: 11))
                            .foregroundStyle(.secondary)
                        Text(match.crr)
                            .font(.appNumber(size: 16))
                    }

                    Spacer()

                    VStack(alignment: .leading) {
                        Text("REQ.")
                            .font(.appCaption(size: 11))
                            .foregroundStyle(.secondary)
                        Text(match.req)
                            .font(.appNumber(size: 16))
                    }
                }
            }
            .padding()
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.cardStroke, lineWidth: 1)
                .padding(.horizontal)
        )
        .padding(.horizontal)
    }
}

#Preview {
    MatchHeaderCard(match: MatchDummyData.match)
        .padding(.vertical)
}
