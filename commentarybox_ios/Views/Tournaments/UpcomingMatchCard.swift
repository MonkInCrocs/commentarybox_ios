//
//  UpcomingMatchCard.swift
//  commentarybox_ios
//
//  Created by Atharv on 23/01/26.
//

import SwiftUI

struct UpcomingMatchCard: View {
    let match: UpcomingMatchCardData
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardStroke, lineWidth: 1)
                )
            
            VStack(spacing: 16) {
                // Header
                HStack {
                    Text(match.matchType)
                        .font(.appCaption(size: 13).weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.1))
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                        Text(match.dateTime)
                    }
                    .font(.appCaption(size: 12))
                    .foregroundStyle(.secondary)
                }
                
                // Teams
                HStack {
                    teamView(team: match.team1, alignment: .center)
                    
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
                    
                    teamView(team: match.team2, alignment: .center)
                }
                
                Divider()
                    .opacity(0.5)
                
                // Venue
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                    Text(match.venue)
                }
                .font(.appCaption(size: 12))
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    @ViewBuilder
    private func teamView(team: TeamMatchInfo, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 8) {
            TeamLogoView(
                logoUrl: team.logoUrl,
                altLogoUrl: team.altLogoUrl,
                systemImage: team.logoSystemImage,
                size: 100
            )
            
            Text(team.shortName)
                .font(.appHeadline(size: 16))
                .multilineTextAlignment(alignment == .center ? .center : (alignment == .leading ? .leading : .trailing))
        }
    }
}

#Preview {
    UpcomingMatchCard(match: .dummy)
        .padding()
}
