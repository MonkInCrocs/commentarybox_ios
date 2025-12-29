//
//  SignInView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 16/01/26.
//


import SwiftUI
import AuthenticationServices
import Supabase

// MARK: - Models
struct UserProfile: Codable {
    let id: String
    var full_name: String?
    var favorite_team: String?
    var favorite_player: String?
}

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
                
                // 4. Check if user already exists in 'users' table
                // Using .value automatically decodes the response into [UserProfile]
                let existingUsers: [UserProfile] = try await supabase.client
                    .from("users")
                    .select()
                    .eq("id", value: userId)
                    .execute()
                    .value
                
                if existingUsers.isEmpty {
                    // 5. Insert new user profile
                    let newUser = UserProfile(
                        id: userId,
                        full_name: fullName.isEmpty ? "New User" : fullName,
                        favorite_team: "",
                        favorite_player: ""
                    )
                    
                    try await supabase.client
                        .from("users")
                        .insert(newUser)
                        .execute()
                    
                    print("Successfully created new user profile.")
                } else {
                    // 6. Update name if we received it and it's currently empty in DB
                    if !fullName.isEmpty && (existingUsers.first?.full_name == nil || existingUsers.first?.full_name == "") {
                        try await supabase.client
                            .from("users")
                            .update(["full_name": fullName])
                            .eq("id", value: userId)
                            .execute()
                        print("Updated existing user's name.")
                    }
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
