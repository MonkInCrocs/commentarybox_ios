//
//  HomePageButtonComponent.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct HomePageButtonComponent<Destination: View>: View {

    let title: String
    let destination: Destination

    var body: some View {
        NavigationLink {
            destination
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.thickMaterial)

                Text(title)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 75)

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
