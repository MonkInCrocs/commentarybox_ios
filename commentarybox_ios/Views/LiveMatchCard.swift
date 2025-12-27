//
//  LiveMatchCard.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct LiveMatchCard: View {
    
    let match: LiveMatch
    
    var body: some View {
        ZStack {
            
            // MARK: - Team 1 Glow (Bottom Leading)
            RadialGradient(
                gradient: Gradient(colors: [
                    match.team1.color.opacity(0.8),
                    Color.clear
                ]),
                center: .bottomLeading,
                startRadius: 20,
                endRadius: 220
            )
            
            // MARK: - Team 2 Glow (Bottom Trailing)
            RadialGradient(
                gradient: Gradient(colors: [
                    match.team2.color.opacity(0.8),
                    Color.clear
                ]),
                center: .bottomTrailing,
                startRadius: 20,
                endRadius: 220
            )
            
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1))
                )

            
            // MARK: - Content
            VStack(spacing: 12) {
                
                // Match Status + Type
                HStack {
                    Text(match.status)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Text(match.matchType)
                        .font(.caption.weight(.semibold))
                }
                
                // Teams Info
                HStack {
                    teamView(
                        match.team1,
                        alignment: .leading,
                        isBatting: match.battingSide == .team1,
                        strikerName: match.strikerName
                    )
                    
                    Spacer()
                    
                    teamView(
                        match.team2,
                        alignment: .trailing,
                        isBatting: match.battingSide == .team2,
                        strikerName: match.strikerName
                    )
                }
                
                // Sticker + Bowler
                VStack(spacing: 4) {
                    Text(match.stickerText)
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(8)
                    
//                    Text("Bowler: \(match.bowlerName)")
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)     // inner padding
            .padding(.vertical)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .frame(height: 170)
    }
}


// MARK: - Team View
private func teamView(
    _ team: TeamMatchInfo,
    alignment: HorizontalAlignment,
    isBatting: Bool,
    strikerName: String
) -> some View {
    
    VStack(alignment: alignment, spacing: 6) {
        
        VStack(spacing: 2) {
            Image(systemName: team.logoSystemImage)
                .font(.title2)
                .foregroundColor(team.color)
                .padding(5)
            
            Text(team.shortName)
                .font(.headline)
        }
        
        Text(team.score)
            .font(.title2.bold())
        
        Text("Ov \(team.overs)")
            .font(.caption)
            .foregroundStyle(.secondary)
        
        Text("RR \(team.runRate)")
            .font(.caption2)
            .foregroundStyle(.secondary)
        
//        if isBatting {
//            
//            
//            Text(strikerName)
//                .font(.caption.weight(.semibold))
//            
//        }
    }
}



#Preview {
    LiveMatchCard(
        match: LiveMatch(
            status: "LIVE",
            matchType: "IND vs AUS • T20",
            team1: TeamMatchInfo(
                name: "India",
                shortName: "IND",
                color: .india,
                score: "145/3",
                overs: "16.2",
                runRate: "8.89",
                logoSystemImage: "flag.fill"
            ),
            team2: TeamMatchInfo(
                name: "Australia",
                shortName: "AUS",
                color: .australiaPrimary,
                score: "—",
                overs: "—",
                runRate: "—",
                logoSystemImage: "flag.fill"
            ),
            stickerText: "Need 38 from 22 balls",
            bowlerName: "Mitchell Starc",
            strikerName: "Virat Kohli",
            battingSide: .team1
        )
    )
    .padding()
}

