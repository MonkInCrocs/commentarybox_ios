import SwiftUI
import Foundation
import PostgREST
import Supabase

struct ProfileView: View {
    @StateObject private var supabase = SupabaseManager.shared

    @State private var fullName: String = ""
    @State private var selectedNationalTeamId: Int?
    @State private var selectedIplTeamId: Int?
    @State private var selectedPlayerId: Int?
    
    @State private var nationalTeams: [Team] = []
    @State private var iplTeams: [Team] = []
    @State private var players: [Player] = []
    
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
                    
                    // MARK: - Information Section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Personal Information")
                            .font(.appTitle(size: 24))
                            .padding(.horizontal)
                        
                        VStack(spacing: 16) {
                            // Name Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Full Name")
                                    .font(.appCaption(size: 12).bold())
                                    .foregroundColor(.secondary)
                                
                                TextField("Enter your name", text: $fullName)
                                    .font(.appBody(size: 16))
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .focused($isFocused)
                            }
                            
                            selectionField(title: "Favorite National Team", selection: $selectedNationalTeamId, options: nationalTeams) { $0.name }
                            selectionField(title: "Favorite IPL Team", selection: $selectedIplTeamId, options: iplTeams) { $0.name }
                            selectionField(title: "Favorite Player", selection: $selectedPlayerId, options: players) { $0.name }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.appYellow.opacity(0.2), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }
                    
                    // MARK: - Primary Action
                    Button(action: {
                        isFocused = false
                        saveProfile()
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Profile Changes")
                                    .font(.appBodyBold(size: 17))
                            }
                        }
                        .foregroundStyle(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.appAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .appAccent.opacity(0.3), radius: 10, y: 5)
                    }
                    .padding(.horizontal)
                    .disabled(isLoading)
                    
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
                        
                        Button {
                            showDeleteAlert = true
                        } label: {
                            Text("Delete Account")
                                .font(.appBody(size: 14))
                                .foregroundColor(.red.opacity(0.8))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 16)
                }
                
                Spacer(minLength: 40)
            }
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
            Text("This action is permanent and cannot be reversed. Are you sure?")
        }
        .task {
            await loadInitialData()
            loadProfileFromManager()
        }
        .onChange(of: supabase.userProfile) { _, _ in
            loadProfileFromManager()
        }
    }
    
    @ViewBuilder
    private func selectionField<T: Identifiable>(title: String, selection: Binding<Int?>, options: [T], nameMapper: @escaping (T) -> String) -> some View where T.ID == Int {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.appCaption(size: 12).bold())
                .foregroundColor(.secondary)
            
            Menu {
                Button("Not Selected") { selection.wrappedValue = nil }
                ForEach(options) { option in
                    Button(nameMapper(option)) {
                        selection.wrappedValue = option.id
                    }
                }
            } label: {
                HStack {
                    Text(options.first(where: { $0.id == selection.wrappedValue }).map(nameMapper) ?? "Select \(title)")
                        .font(.appBody(size: 16))
                        .foregroundColor(selection.wrappedValue == nil ? .secondary : .primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.appCaption(size: 10))
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func loadInitialData() async {
        do {
            async let fetchedNationalTeams = supabase.fetchTeams(type: "national")
            async let fetchedIplTeams = supabase.fetchTeams(type: "ipl")
            async let fetchedPlayers = supabase.fetchPlayers()
            
            self.nationalTeams = try await fetchedNationalTeams
            self.iplTeams = try await fetchedIplTeams
            self.players = try await fetchedPlayers
        } catch {
            print("Error loading initial data:", error.localizedDescription)
        }
    }
    
    private func loadProfileFromManager() {
        guard let profile = supabase.userProfile else { return }
        fullName = profile.full_name ?? ""
        selectedNationalTeamId = profile.national_team_id
        selectedIplTeamId = profile.ipl_team_id
        selectedPlayerId = profile.fav_player_id
    }

    private func saveProfile() {
        isLoading = true
        Task {
            do {
                guard let userId = supabase.client.auth.currentUser?.id else {
                    isLoading = false
                    return
                }
                
                let profile = UserProfile(
                    id: userId,
                    full_name: fullName,
                    national_team_id: selectedNationalTeamId,
                    ipl_team_id: selectedIplTeamId,
                    fav_player_id: selectedPlayerId,
                    mini_challenge_score: supabase.userProfile?.mini_challenge_score
                )
                
                try await supabase.updateUserProfile(profile)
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
                guard let userId = supabase.client.auth.currentUser?.id else {
                    isLoading = false
                    return
                }
                
                // 1. Delete from users table
                try await supabase.client
                    .from("users")
                    .delete()
                    .eq("id", value: userId.uuidString)
                    .execute()
                
                // 2. Sign out (This will trigger navigation back to login via commentarybox_iosApp.swift)
                try await supabase.signOut()
            } catch {
                print("Error deleting account:", error.localizedDescription)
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

#Preview {
    ProfileView()
}
