//
//  PreviousMatchCard.swift
//  commentarybox_ios
//
//  Created by Atharv on 23/01/26.
//

import SwiftUI

struct PreviousMatchCard: View {
    let match: PreviousMatchCardData
    let team1: TeamMatchInfo
    let team2: TeamMatchInfo
    let date: String
    let venue: String
    let result: String
    
    // Initializer to support data passing
    init(team1: TeamMatchInfo,
         team2: TeamMatchInfo,
         date: String,
         venue: String,
         result: String,
         matchData: PreviousMatchCardData? = nil
    ) {
        self.team1 = team1
        self.team2 = team2
        self.date = date
        self.venue = venue
        self.result = result
        
        // If matchData is provided, use it, otherwise constructs simplified one
        if let data = matchData {
            self.match = data
        } else {
            self.match = PreviousMatchCardData(
                id: UUID(),
                matchType: "Match", // Default if not passed
                team1: team1,
                team2: team2,
                result: result,
                venue: venue,
                date: date
            )
        }
    }
    
    // Direct initializer for Data Model
    init(match: PreviousMatchCardData) {
        self.match = match
        self.team1 = match.team1
        self.team2 = match.team2
        self.date = match.date
        self.venue = match.venue
        self.result = match.result
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardStroke, lineWidth: 1)
                )
            
            VStack(spacing: 12) {
                // Header
                HStack {
                    Text(match.matchType)
                        .font(.appCaption(size: 13).weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.appAccent.opacity(0.1))
                        .clipShape(Capsule())

                    Spacer()
                    
                    Text(date)
                        .font(.appCaption(size: 12))
                        .foregroundStyle(.secondary)
                }
                
                // Teams
                HStack {
                    teamView(team: team1, alignment: .leading)
                    Spacer()
                    
                    VStack(spacing: 8) {
                        Text("VS")
                            .font(.appBodyBold(size: 18))
                            .fontWeight(.black)
                            .foregroundStyle(.tertiary)
                            .padding()
                            .background(Circle().fill(.ultraThinMaterial))
                    }

                    Spacer()
                    teamView(team: team2, alignment: .trailing)
                }
                
                Divider()
                    .opacity(0.5)
                
                // Footer (Result & Venue)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(result)
                            .font(.appCaption(size: 13))
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.green) // Or dynamic based on winner
                        
                        Text(venue)
                            .font(.appCaption(size: 11))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                }
            }
            .padding()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    @ViewBuilder
    private func teamView(team: TeamMatchInfo, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 6) {
            VStack(alignment: .center, spacing: 4) {
                TeamLogoView(
                    logoUrl: team.logoUrl,
                    altLogoUrl: team.altLogoUrl,
                    systemImage: team.logoSystemImage,
                    size: 70
                )
                
                Text(team.shortName)
                    .font(.appHeadline(size: 16))
                    .multilineTextAlignment(.center)
            }
            
            Text(team.score)
                .font(.appNumber(size: 20))
            
            Text("Ov \(team.overs)")
                .font(.appNumber(size: 12))
                .foregroundStyle(.secondary)
        }
    }
}
