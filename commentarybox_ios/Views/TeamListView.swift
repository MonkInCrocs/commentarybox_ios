//
//  TeamListView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//

import SwiftUI

struct TeamListView: View {

    let format: MatchFormat
    @State private var teams: [Team] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 12) {
            if isLoading {
                ProgressView()
                    .padding()
            } else if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .padding()
            } else {
                if teams.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "flag.2.crossed.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.secondary.opacity(0.5))
                        Text("No data available")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 100)
                } else {
                    ForEach(teams) { team in
                        NavigationLink {
                            PlayerListView(team: team, format: format)
                        } label: {
                            HStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(Color.blue.opacity(0.1))
                                        .frame(width: 50, height: 50)
                                    
                                    if let imagePath = team.imagePath, let url = URL(string: imagePath) {
                                        AsyncImage(url: url) { image in
                                            image.resizable()
                                                 .aspectRatio(contentMode: .fit)
                                        } placeholder: {
                                            ProgressView()
                                        }
                                        .frame(width: 30, height: 30)
                                    } else {
                                        Image(systemName: "flag.fill")
                                            .font(.title3)
                                            .foregroundColor(.blue)
                                    }
                                }

                                Text(team.name)
                                    .font(.headline)

                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary.opacity(0.5))
                            }
                            .padding()
                            .background(.thickMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)
                    }
                }
            }
        }
        .task {
            await fetchTeams()
        }
    }

    private func fetchTeams() async {
        isLoading = true
        do {
            teams = try await SupabaseManager.shared.fetchTeams()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
