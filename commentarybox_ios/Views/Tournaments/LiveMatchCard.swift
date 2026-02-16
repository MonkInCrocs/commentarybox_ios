//
//  LiveMatchCard.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct LiveMatchCard: View {
    
    let match: LiveMatchCardData
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardStroke, lineWidth: 1)
                )
            
            // Content
            VStack(spacing: 14) {
                // Match Status + Type
                HStack {
                    Label(match.status, systemImage: "livephoto")
                        .font(.appCaption(size: 11).weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red)
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    Text(match.matchType)
                        .font(.appCaption(size: 13).weight(.semibold))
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
                        .font(.appCaption(size: 11))
                        .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Win Prob: **\(match.winProbability)**")
                                .foregroundStyle(.appAccent)
                        }
                        .font(.appNumber(size: 11))
                    }
                }
            }
            .padding()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .frame(minHeight: 180) // Use minHeight instead of fixed height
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
        VStack(alignment: .center, spacing: 4) {
            TeamLogoView(
                logoUrl: team.logoUrl,
                altLogoUrl: team.altLogoUrl,
                systemImage: team.logoSystemImage,
                size: 70
            )
            
            Text(team.name)
                .font(.appHeadline(size: 16))
                .multilineTextAlignment(.center)
        }
        
        Text(team.score)
            .font(.appNumber(size: 20))
        
        Text("Ov \(team.overs)")
            .font(.appNumber(size: 12))
            .foregroundStyle(.secondary)
        
        Text("RR \(team.runRate)")
            .font(.appNumber(size: 12))
            .foregroundStyle(.secondary)
    }
}



#Preview {
    LiveMatchCard(match: .dummy)
        .padding()
}
