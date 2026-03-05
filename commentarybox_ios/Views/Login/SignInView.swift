//
//  SignInView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 16/01/26.
//


import SwiftUI
import AuthenticationServices
import Supabase

// MARK: - View
struct SignInView: View {
    @StateObject private var supabase = SupabaseManager.shared
    @State private var fullName: String = ""
    @State private var isProcessing: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            if isProcessing {
                ProgressView("Signing in...")
            } else {
                SignInWithAppleButton { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    handleAppleSignIn(result)
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.appYellow, lineWidth: 1)
                )
                .padding()
            }
        }
    }
    
    // MARK: - Logic
    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        isProcessing = true
        
        Task {
            do {
                // 1. Extract Credentials
                guard
                    let credential = try result.get().credential as? ASAuthorizationAppleIDCredential,
                    let idTokenData = credential.identityToken,
                    let idToken = String(data: idTokenData, encoding: .utf8)
                else {
                    isProcessing = false
                    return
                }
                
                // 2. Sign in to Supabase Auth
                let authResult = try await supabase.client.auth.signInWithIdToken(
                    credentials: .init(provider: .apple, idToken: idToken)
                )
                
                let userId = authResult.user.id.uuidString
                
                // 3. Capture Full Name (Apple only sends this on the FIRST sign-in)
                if let name = credential.fullName {
                    let firstName = name.givenName ?? ""
                    let lastName = name.familyName ?? ""
                    let combinedName = "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
                    
                    if !combinedName.isEmpty {
                        self.fullName = combinedName
                    }
                }
                
                // 4. Fetch existing profile
                print("🔍 [SignIn] Checking for existing profile for UID: \(userId)")
                let response: PostgrestResponse<[UserProfile]> = try await supabase.client
                    .from("users")
                    .select()
                    .eq("id", value: userId)
                    .execute()
                
                let existingProfile = response.value.first
                
                if let profile = existingProfile {
                    print("✅ [SignIn] Found existing profile: \(profile.full_name ?? "nil")")
                    
                    // Update name only if we got a new one from Apple and current is empty
                    if !fullName.isEmpty && (profile.full_name == nil || profile.full_name?.isEmpty == true || profile.full_name == "New User") {
                        var updatedProfile = profile
                        updatedProfile.full_name = fullName
                        try await supabase.updateUserProfile(updatedProfile)
                        print("📝 [SignIn] Updated existing profile name to: \(fullName)")
                    } else {
                        // Just load it into state
                        await supabase.fetchUserProfile()
                    }
                } else {
                    print("🆕 [SignIn] No profile found. Creating new one.")
                    // 5. Create new profile
                    let newUser = UserProfile(
                        id: authResult.user.id,
                        full_name: fullName.isEmpty ? "New User" : fullName,
                        national_team_id: nil,
                        ipl_team_id: nil,
                        fav_player_id: nil,
                        mini_challenge_score: 0
                    )
                    
                    try await supabase.updateUserProfile(newUser)
                    print("✨ [SignIn] Successfully created new user profile.")
                }
                
                isProcessing = false
                // Handle navigation to your main app screen here (e.g., updating an AppState)
                
            } catch {
                isProcessing = false
                print("Authentication Error: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    SignInView()
        .padding()
}
