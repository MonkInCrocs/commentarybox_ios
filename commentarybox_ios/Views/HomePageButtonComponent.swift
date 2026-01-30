//
//  HomePageButtonComponent.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct HomePageButtonComponent<Destination: View>: View {

    let title: String
    let assetName: String?
    let destination: Destination

    init(title: String, assetName: String? = nil, destination: Destination) {
        self.title = title
        self.assetName = assetName
        self.destination = destination
    }

    var body: some View {
        NavigationLink {
            destination
        } label: {
            VStack(spacing: 12) {
                if let assetName = assetName {
                    Color.randomSVGGradient()
                        .mask(
                            Image(assetName)
                                .resizable()
                                .scaledToFit()
                        )
                        .frame(width: 44, height: 44)
                }
                
                Text(title)
                    .font(.appHeadline(size: 18))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 110)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        HomePageButtonComponent(
            title: "Go to Details",
            destination: Text("Destination View")
                .padding()
        )
        .padding()
    }
}
