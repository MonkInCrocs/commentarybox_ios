//
//  ContentView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        if #available(iOS 26.0, *) {
            TabView {
                NavigationStack {
                    HomeView()
                }
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                
                NavigationStack {
                    TournamentView()
                }
                .tabItem {
                    Image(systemName: "list.bullet.rectangle")
                    Text("Tournaments")
                }
                
                NavigationStack {
                    PositionView()
                }
                .tabItem {
                    Image(systemName: "rosette")
                    Text("Ranking")
                }
                
                NavigationStack {
                    FavouriteView()
                }
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Favourites")
                }
                
                NavigationStack {
                    ProfileView()
                }
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
            }
            .tabBarMinimizeBehavior(.onScrollDown)
        } else {
            TabView {
                NavigationStack {
                    HomeView()
                }
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                
                NavigationStack {
                    TournamentView()
                }
                .tabItem {
                    Image(systemName: "list.bullet.rectangle")
                    Text("Tournaments")
                }
                
                NavigationStack {
                    PositionView()
                }
                .tabItem {
                    Image(systemName: "rosette")
                    Text("Ranking")
                }
                
                NavigationStack {
                    FavouriteView()
                }
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Favourites")
                }
                
                NavigationStack {
                    ProfileView()
                }
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
