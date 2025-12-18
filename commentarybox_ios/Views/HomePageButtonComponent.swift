//
//  HomePageButtonComponent.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

import SwiftUI

struct HomePageButtonComponent<Destination: View>: View {

    // MARK: - Configurable Properties
    let title: String
    let gradient: LinearGradient
    let destination: Destination

    var body: some View {
        NavigationLink {
            destination
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(gradient)
                            .opacity(0.1)
                    )

                Text(title)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 75)
//            .padding(2)
        }
        .buttonStyle(.plain)
    }
}


#Preview {
    NavigationStack {
        HomePageButtonComponent(
            title: "Go to Details",
            gradient: LinearGradient(
                colors: [.blue, .purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            destination: Text("Destination View")
                .padding()
        )
        .padding()
    }
}
