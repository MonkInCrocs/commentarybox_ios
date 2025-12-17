//
//  ContentView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            TournamentView()
                .tabItem {
                    Image(systemName: "list.bullet.rectangle")
                    Text("Tournaments")
                }
            
            ComparisonView()
                .tabItem {
                    Image(systemName: "flag.2.crossed.fill")
                    Text("Compare")
                }
            
            FavouriteView()
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Favourites")
                }
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

#Preview {
    ContentView()
}


