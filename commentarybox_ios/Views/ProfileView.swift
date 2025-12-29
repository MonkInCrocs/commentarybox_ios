//
//  ProfileView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI
import SwiftUI
import Auth
import PostgREST
import Supabase

struct ProfileView: View {
    @StateObject private var supabase = SupabaseManager.shared

    @State private var fullName: String = ""
    @State private var favoriteTeam: String = ""
    @State private var favoritePlayer: String = ""
    @FocusState private var isFocused: Bool
    @State private var showSuccessAlert: Bool = false
    @State private var isLoading: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // Profile Section
                VStack(alignment: .leading, spacing: 20) {
                    Text("Personal Information")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(spacing: 15) {
                        TextField("Full Name", text: $fullName)
                            .textFieldStyle(.roundedBorder)
                            .focused($isFocused)
                        
                        TextField("Favorite Team", text: $favoriteTeam)
                            .textFieldStyle(.roundedBorder)
                            .focused($isFocused)
                        
                        TextField("Favorite Player", text: $favoritePlayer)
                            .textFieldStyle(.roundedBorder)
                            .focused($isFocused)
                    }
                    .padding(.horizontal)
                }
                
                // Save Button
                Button(action: {
                    isFocused = false
                    saveProfile()
                }) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Save Changes")
                            .fontWeight(.semibold)
                    }
                }
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .cornerRadius(10)
                .padding(.horizontal)
                .disabled(isLoading)

                Divider()
                    .padding(.vertical)

                // Logout Button
                Button(action: {
                    Task {
                        try? await supabase.signOut()
                    }
                }) {
                    Text("Log Out")
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.red, lineWidth: 1)
                        )
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.vertical)
        }
        .navigationTitle("Profile")
        .alert("Success", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Profile updated successfully")
        }
        .task {
            await loadProfile()
        }
    }
    
    private func loadProfile() async {
        do {
            guard let userId = supabase.client.auth.currentUser?.id else { return }
            let response = try await supabase.client
                .from("users")
                .select("full_name, favorite_team, favorite_player")
                .eq("id", value: userId)
                .execute()
            
            let jsonObject = try JSONSerialization.jsonObject(with: response.data, options: [])
            if let dict = (jsonObject as? [String: Any]) ?? (jsonObject as? [[String: Any]])?.first {
                fullName = dict["full_name"] as? String ?? ""
                favoriteTeam = dict["favorite_team"] as? String ?? ""
                favoritePlayer = dict["favorite_player"] as? String ?? ""
            }
        } catch {
            print("Error loading profile:", error.localizedDescription)
        }
    }
    
    private func saveProfile() {
        isLoading = true
        Task {
            do {
                guard let userId = supabase.client.auth.currentUser?.id else {
                    isLoading = false
                    return
                }
                
                try await supabase.client
                    .from("users")
                    .update([
                        "full_name": fullName,
                        "favorite_team": favoriteTeam,
                        "favorite_player": favoritePlayer
                    ])
                    .eq("id", value: userId)
                    .execute()
                
                showSuccessAlert = true
            } catch {
                print("Error saving profile:", error.localizedDescription)
            }
            isLoading = false
        }
    }
}
