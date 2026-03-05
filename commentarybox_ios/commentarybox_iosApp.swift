//
//  commentarybox_iosApp.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI
import GoogleMobileAds
import RevenueCat

@main
struct commentarybox_iosApp: App {
    @StateObject private var supabase = SupabaseManager.shared
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    
    init() {
        // Configure RevenueCat first before any other managers are accessed
        Purchases.configure(withAPIKey: "appl_CzVcSVCNuPMnUUjsWQeIdNZqoFo")
        SubscriptionManager.shared.setup()
        
        _ = LiveActivityManager.shared // Initialize to start observing if enabled
        configureAds()
        ATTConsent.requestTracking()
    }

    func configureAds() {
        #if DEBUG
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = []
        #else
        // Use KVC to avoid 'appStoreReceiptURL' deprecation warning in iOS 18 while staying synchronous
        if let receiptURL = Bundle.main.value(forKey: "appStoreReceiptURL") as? URL,
           receiptURL.lastPathComponent == "sandboxReceipt" {
            MobileAds.shared.requestConfiguration.testDeviceIdentifiers = []
        }
        #endif

        MobileAds.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if supabase.isAuthenticated {
                    ContentView()
                } else {
                    LoginView()
                }
            }
            .environmentObject(subscriptionManager)
        }
    }
}
