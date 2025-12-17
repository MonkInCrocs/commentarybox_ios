//
//  HomeView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack {
                    ForEach(0..<50) { i in
                        Text("Row \(i)")
                            .padding()
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                    } label: {
                        Text("Premium")
                                       .font(.headline)
                    }
                }
            }
        }
    }
}

#Preview {
    HomeView()
}
