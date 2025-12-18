//
//  LiveMatchCard.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct LiveMatchCard: View {
    
    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(.ultraThinMaterial)
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(red: 0.8, green: 0.0, blue: 0.05),
                            lineWidth: 1)
                
            )
    }
}

#Preview {
    LiveMatchCard()
}
