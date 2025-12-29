//
//  SupabaseManager.swift
//  commentarybox_ios
//
//  Created by Atharv  on 16/01/26.
//


import Foundation
import Supabase
import Combine

@MainActor
final class SupabaseManager: ObservableObject {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    @Published var isAuthenticated: Bool = false

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://vgcfmpmgfcdtorxcwbrv.supabase.co")!,
            supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZnY2ZtcG1nZmNkdG9yeGN3YnJ2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc2MTcyNjAsImV4cCI6MjA4MzE5MzI2MH0.36Af-cd6O3ZN6YiB_tgAXFbZMTqfuY-6Q-8eA3lu4to",
            options: SupabaseClientOptions(
                auth: .init(emitLocalSessionAsInitialSession: true)
            )
        )

        Task {
            let session = try? await client.auth.session
            self.isAuthenticated = session != nil && !session!.isExpired

            // Listen for auth state changes
            for await state in client.auth.authStateChanges {
                self.isAuthenticated = state.session != nil && !state.session!.isExpired
            }
        }
    }

    func signOut() async throws {
        try await client.auth.signOut()
        isAuthenticated = false
    }

    // MARK: - Data Fetching

    func fetchLeagues() async throws -> [League] {
        return try await client
            .from("leagues")
            .select()
            .execute()
            .value
    }

    func fetchTeams() async throws -> [Team] {
        return try await client
            .from("teams")
            .select()
            .execute()
            .value
    }

    func fetchPlayers() async throws -> [Player] {
        return try await client
            .from("players")
            .select()
            .execute()
            .value
    }

    func fetchSeasons(for leagueId: Int) async throws -> [Season] {
        return try await client
            .from("seasons")
            .select()
            .eq("league_id", value: leagueId)
            .execute()
            .value
    }

    func fetchStandings(for seasonId: Int) async throws -> [Standing] {
        return try await client
            .from("standings")
            .select()
            .eq("season_id", value: seasonId)
            .execute()
            .value
    }

    func fetchPlayerCareer(for playerId: Int) async throws -> [PlayerCareer] {
        return try await client
            .from("player_careers")
            .select()
            .eq("player_id", value: playerId)
            .execute()
            .value
    }

    func fetchPositions() async throws -> [Position] {
        return try await client
            .from("positions")
            .select()
            .execute()
            .value
    }
}
