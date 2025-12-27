//
//  NewMatchCard.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct UpcomingMatchCard: View {
    
    let match: UpcomingMatch
    
    var body: some View {
        ZStack {
            
            // MARK: - Team Color Glows
            RadialGradient(
                gradient: Gradient(colors: [
                    match.team1.color.opacity(0.6),
                    Color.clear
                ]),
                center: .bottomLeading,
                startRadius: 20,
                endRadius: 200
            )
            
            RadialGradient(
                gradient: Gradient(colors: [
                    match.team2.color.opacity(0.6),
                    Color.clear
                ]),
                center: .bottomTrailing,
                startRadius: 20,
                endRadius: 200
            )
            
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1))
                )

            
            // MARK: - Content
            VStack(spacing: 14) {
                
                // Match Type
                Text(match.matchType)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                
                // Teams
                HStack {
                    teamView(match.team1, alignment: .leading)
                    
                    Spacer()
                    
                    Text("vs")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    teamView(match.team2, alignment: .trailing)
                }
                
                // Venue + Time
                VStack(spacing: 4) {
                    Text(match.venue)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    
                    Text(match.dateTime)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .frame(width: 320)
        .frame(height: 160)
    }
    
    // MARK: - Team View
    private func teamView(
        _ team: TeamMatchInfo,
        alignment: HorizontalAlignment
    ) -> some View {
        
        VStack(alignment: alignment, spacing: 6) {
            Image(systemName: team.logoSystemImage)
                .font(.title2)
                .foregroundColor(team.color)
            
            Text(team.shortName)
                .font(.headline)
        }
    }
}


#Preview {
    UpcomingMatchCard(
        match: UpcomingMatch(
            team1: TeamMatchInfo(
                name: "India",
                shortName: "IND",
                color: .india,
                score: "",
                overs: "",
                runRate: "",
                logoSystemImage: "flag.fill"
            ),
            team2: TeamMatchInfo(
                name: "England",
                shortName: "ENG",
                color: .england,
                score: "",
                overs: "",
                runRate: "",
                logoSystemImage: "flag.fill"
            ),
            matchType: "IND vs ENG • ODI",
            venue: "Wankhede Stadium, Mumbai",
            dateTime: "28 Dec 2025 • 7:30 PM IST"
        )
    )
    .padding()
}
