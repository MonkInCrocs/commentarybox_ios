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
            // Background with Team Colors as accents
            LinearGradient(
                gradient: Gradient(colors: [
                    match.team1.color.opacity(0.4),
                    match.team2.color.opacity(0.4)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .background(.thinMaterial) // HIG compliant depth effect
            
            // Content
            VStack(spacing: 14) {
                // Match Status + Type
                HStack {
                    Label(match.status, systemImage: "livephoto")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red)
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    Text(match.matchType)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                
                // Teams Info
                HStack(alignment: .center) {
                    teamView(
                        match.team1,
                        alignment: .leading,
                        isBatting: match.battingSide == .team1,
                        strikerName: match.strikerName
                    )
                    
                    VStack(spacing: 4) {
                        Text("vs")
                            .font(.caption.italic())
                            .foregroundStyle(.secondary)
                    }
                    .frame(width: 30)
                    
                    teamView(
                        match.team2,
                        alignment: .trailing,
                        isBatting: match.battingSide == .team2,
                        strikerName: match.strikerName
                    )
                }
                
                // Stats & Win Probability
                VStack(spacing: 8) {
                    Divider()
                        .opacity(0.5)

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Striker: **\(match.strikerName)**")
                            Text("Bowler: \(match.bowlerName)")
                        }
                        .font(.caption)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Win Prob: **\(match.winProbability)**")
                                .foregroundStyle(.blue)
                        }
                        .font(.caption)
                    }
                }
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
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
            runsMade: "145",
            runsRequired: "38",
            winProbability: "65%",
            battingSide: .team1
        )
    )
    .padding()
}

