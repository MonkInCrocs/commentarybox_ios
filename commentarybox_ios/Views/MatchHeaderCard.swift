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

            // MARK: - Team Gradient
            LinearGradient(
                colors: [
                    match.teamPrimaryColor.opacity(0.95),
                    (match.teamSecondaryColor ?? match.teamPrimaryColor)
                        .opacity(0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 12) {

                HStack {
                    Text(match.teamName)
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(match.innings)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))

                    Spacer()

                    if match.isLive {
                        Text("LIVE")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.25))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }

                HStack(alignment: .bottom, spacing: 6) {
                    Text(match.score)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(match.overs)
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.8))
                }

                Text(match.statusText)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.9))

                HStack {
                    VStack(alignment: .leading) {
                        Text("CRR")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                        Text(match.crr)
                            .font(.headline)
                    }

                    Spacer()

                    VStack(alignment: .leading) {
                        Text("REQ.")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                        Text(match.req)
                            .font(.headline)
                    }
                }
            }
            .foregroundStyle(.white)
            .padding()
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
    }
}
