//
//  ContentView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI
import StoreKit
import RevenueCatUI

struct ContentView: View {
    @AppStorage("firstUseDate") private var firstUseDate: Double = 0
    @AppStorage("lastPaywallDate") private var lastPaywallDate: Double = 0
    @AppStorage("lastReviewDate") private var lastReviewDate: Double = 0
    
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var showPaywall = false
    
    var body: some View {
        Group {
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
                        ProfileView()
                    }
                    .tabItem {
                        Image(systemName: "person.fill")
                        Text("Profile")
                    }
                }
            }
        }
        .onAppear {
            initializeFirstUse()
            checkPopups()
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .active {
                checkPopups()
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
    
    private func initializeFirstUse() {
        if firstUseDate == 0 {
            let now = Date().timeIntervalSince1970
            firstUseDate = now
            lastPaywallDate = now
            lastReviewDate = now
        }
    }

    private func checkPopups() {
        guard firstUseDate != 0 else { return }
        
        let now = Date().timeIntervalSince1970
        let daysSinceFirstUse = (now - firstUseDate) / (24 * 60 * 60)
        
        // Check Review Popup (every 30 days)
        let daysSinceLastReview = (now - lastReviewDate) / (24 * 60 * 60)
        if daysSinceFirstUse >= 30 && daysSinceLastReview >= 30 {
            requestReview()
            lastReviewDate = now
            return // Show only one at a time
        }
        
        // Check Paywall Popup (every 3 days for non-premium)
        if !subscriptionManager.isPremium {
            let daysSinceLastPaywall = (now - lastPaywallDate) / (24 * 60 * 60)
            if daysSinceFirstUse >= 3 && daysSinceLastPaywall >= 3 {
                showPaywall = true
                lastPaywallDate = now
            }
        }
    }
}

#Preview {
    ContentView()
}
