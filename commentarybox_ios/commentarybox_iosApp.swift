//
//  commentarybox_iosApp.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

@main
struct commentarybox_iosApp: App {
    @StateObject private var supabase = SupabaseManager.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if supabase.isAuthenticated {
                    ContentView()
                } else {
                    LoginView()
                }
            }
        }
    }
}
