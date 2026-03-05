import SwiftUI
import Foundation
import PostgREST
import Supabase

struct ProfileView: View {
    @StateObject private var supabase = SupabaseManager.shared
    @StateObject private var liveActivityManager = LiveActivityManager.shared

    @State private var fullName: String = ""
    
    @FocusState private var isFocused: Bool
    @State private var showSuccessAlert: Bool = false
    @State private var showDeleteAlert: Bool = false
    @State private var showErrorAlert: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // MARK: - Header Section
                VStack(spacing: 16) {
                    Circle()
                        .fill(Color.appAccent.opacity(0.1))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle()
                                .stroke(Color.appAccent.opacity(0.2), lineWidth: 2)
                        )
                        .overlay(
                            Text(fullName.prefix(1).uppercased())
                                .font(.appBodyBold(size: 40))
                                .foregroundStyle(.appAccent)
                        )
                    
                    VStack(spacing: 12) {
                        TextField("Enter your name", text: $fullName)
                            .font(.appBodyBold(size: 20))
                            .multilineTextAlignment(.center)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(maxWidth: 250)
                            .focused($isFocused)

                        if fullName != (supabase.userProfile?.full_name ?? "") {
                            Button(action: {
                                isFocused = false
                                saveProfile()
                            }) {
                                if isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Save Name")
                                        .font(.appBodyBold(size: 16))
                                }
                            }
                            .frame(width: 150, height: 40)
                            .background(Color.appAccent)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                            .disabled(isLoading || fullName.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                }
                .padding(.top, 40)
                
                // MARK: - User Stats Section
                VStack(spacing: 24) {
                    if let score = supabase.userProfile?.mini_challenge_score {
                        VStack(spacing: 8) {
                            HStack {
                                Image(systemName: "trophy.fill")
                                    .foregroundStyle(.yellow)
                                Text("Quiz Master Score")
                                    .font(.appHeadline(size: 18))
                                Spacer()
                                Text("\(score)")
                                    .font(.appNumber(size: 28))
                                    .foregroundStyle(.appAccent)
                            }
                            
                            ProgressView(value: min(Double(score), 1000), total: 1000)
                                .tint(.appAccent)
                            
                            Text("Keep playing to climb the leaderboard!")
                                .font(.appCaption(size: 12))
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.appYellow.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }

                    if liveActivityManager.isActivityEnabled {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Live Activity Manager")
                                .font(.appHeadline(size: 18))
                                .padding(.leading, 4)
                            
                            VStack(spacing: 12) {
                                LeagueSelectionButton(
                                    title: "ICC T20 World Cup",
                                    leagueId: "17",
                                    icon: "trophy.fill",
                                    isSelected: liveActivityManager.selectedLeagueId == "17"
                                ) {
                                    Task {
                                        await liveActivityManager.updateSelectedLeague(leagueId: liveActivityManager.selectedLeagueId == "17" ? nil : "17")
                                    }
                                }
                                
                                LeagueSelectionButton(
                                    title: "IPL",
                                    leagueId: "1",
                                    icon: "star.fill",
                                    isSelected: liveActivityManager.selectedLeagueId == "1"
                                ) {
                                    Task {
                                        await liveActivityManager.updateSelectedLeague(leagueId: liveActivityManager.selectedLeagueId == "1" ? nil : "1")
                                    }
                                }
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.cardStroke, lineWidth: 1)
                            )
                        }
                        .padding(.horizontal)
                    }

                    // MARK: - Danger Zone
                    VStack(spacing: 16) {
                        Button {
                            Task { try? await supabase.signOut() }
                        } label: {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Log Out")
                                    .font(.appHeadline(size: 17))
                            }
                            .font(.headline)
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .accessibilityLabel("Log Out")
                        
                        Button {
                            showDeleteAlert = true
                        } label: {
                            Text("Delete Account")
                                .font(.appBody(size: 14))
                                .foregroundColor(.red.opacity(0.8))
                        }
                        .accessibilityLabel("Delete Account")
                        
                        Button {
                            if let url = URL(string: "https://roguestudios21.github.io/commentary-box-website/privacy.html") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Text("Privacy Policy")
                                .font(.appCaption(size: 12))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal)
                    .padding(.top, 16)
                } // end VStack(spacing: 24)
                
                Spacer(minLength: 40)
            } // end VStack(spacing: 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
        .alert("Success", isPresented: $showSuccessAlert) {
            Button("Great!", role: .cancel) { }
        } message: {
            Text("Your profile has been updated.")
        }
        .alert("Error", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "Something went wrong. Please try again.")
        }
        .alert("Delete Account?", isPresented: $showDeleteAlert) {
            Button("Keep Account", role: .cancel) { }
            Button("Delete Forever", role: .destructive) {
                deleteAccount()
            }
        } message: {
            Text("This action will permanently delete your scores and preferences from our database. Note that technical account record deletion from our identity provider may take up to 24 hours to process fully. Are you sure?")
        }
        .task {
            await loadInitialData()
            loadProfileFromManager()
        }
        .onChange(of: supabase.userProfile) { _, _ in
            loadProfileFromManager()
        }
    }
    


    private func loadInitialData() async {
        // No data to load anymore
    }
    
    private func loadProfileFromManager() {
        guard let profile = supabase.userProfile else { return }
        fullName = profile.full_name ?? ""
    }

    private func saveProfile() {
        isLoading = true
        Task {
            do {
                guard let userId = supabase.client.auth.currentUser?.id else {
                    isLoading = false
                    return
                }
                
                let combinedName = fullName.trimmingCharacters(in: .whitespaces)

                if combinedName.isEmpty {
                    errorMessage = "Name cannot be empty."
                    showErrorAlert = true
                    isLoading = false
                    return
                }
                
                let profile = UserProfile(
                    id: userId,
                    full_name: fullName,
                    national_team_id: nil,
                    ipl_team_id: nil,
                    fav_player_id: nil,
                    mini_challenge_score: supabase.userProfile?.mini_challenge_score
                )
                
                try await supabase.updateUserProfile(profile)
                await supabase.fetchUserProfile() // Auto-refresh local state
                showSuccessAlert = true
            } catch {
                errorMessage = AppError.from(error).errorDescription
                showErrorAlert = true
                print("Error saving profile:", error.localizedDescription)
            }
            isLoading = false
        }
    }

    private func deleteAccount() {
        isLoading = true
        Task {
            do {
                // Call the Edge Function to delete both Auth and Database records
                // The Edge Function will verify the user's JWT automatically
                try await supabase.client.functions
                    .invoke("delete-user", options: .init(method: .post))
                
                // Sign out (This will trigger navigation back to login)
                try await supabase.signOut()
            } catch {
                print("Error deleting account via Edge Function:", error.localizedDescription)
                // Fallback to local sign out if function fails, though database records might remain
                try? await supabase.signOut()
            }
            isLoading = false
        }
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

struct LeagueSelectionButton: View {
    let title: String
    let leagueId: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(isSelected ? .appAccent : .secondary)
                
                Text(title)
                    .font(.appBodyBold(size: 16))
                    .foregroundStyle(isSelected ? .appAccent : .primary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.appAccent)
                }
            }
            .padding()
            .background(isSelected ? Color.appAccent.opacity(0.1) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.appAccent.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(isSelected ? "Selected" : "Select") \(title) for Live Activities")
    }
}

#Preview {
    ProfileView()
}
