//
//  ComparisonView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 17/12/25.
//

import SwiftUI

struct ComparisonView: View {
    
    @StateObject private var viewModel = ComparisonViewModel()
    
    @State private var isShowingPicker1 = false
    @State private var isShowingPicker2 = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // MARK: - Header Selection
                HStack(spacing: 16) {
                    playerSelectionCard(player: viewModel.player1, label: "Player 1") { isShowingPicker1 = true }
                    
                    VStack(spacing: 8) {
                        Text("VS")
                            .font(.appBodyBold(size: 18))
                            .fontWeight(.black)
                            .foregroundStyle(.tertiary)
                            .padding()
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    
                    playerSelectionCard(player: viewModel.player2, label: "Player 2") { isShowingPicker2 = true }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                // MARK: - Comparison Content
                if viewModel.isLoadingStats {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Comparing stats...")
                            .font(.appBody(size: 15))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                } else if let c1 = viewModel.career1, let c2 = viewModel.career2 {
                    VStack(spacing: 24) {
                        comparisonSection(title: "Batting Performance") {
                            statBar(label: "Matches", val1: Double(c1.matches), val2: Double(c2.matches))
                            statBar(label: "Runs", val1: Double(c1.runsScored), val2: Double(c2.runsScored))
                            statBar(label: "Avg", val1: c1.average, val2: c2.average)
                            statBar(label: "S/R", val1: c1.strikeRate, val2: c2.strikeRate)
                            statBar(label: "100s", val1: Double(c1.hundreds), val2: Double(c2.hundreds))
                            statBar(label: "50s", val1: Double(c1.fifties), val2: Double(c2.fifties))
                        }
                        
                        comparisonSection(title: "Bowling Performance") {
                            statBar(label: "Wickets", val1: Double(c1.wickets), val2: Double(c2.wickets))
                            statBar(label: "Economy", val1: c1.economy, val2: c2.economy, lowerIsBetter: true)
                        }
                    }
                    .padding(.horizontal)
                } else if viewModel.player1 != nil && viewModel.player2 != nil {
                    VStack(spacing: 12) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 50))
                            .foregroundStyle(.secondary.opacity(0.3))
                        Text("Career data not found for one or more players.")
                            .font(.appBody(size: 15))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.top, 40)
                } else {
                    emptyState
                }
            }
            .padding(.bottom, 30)
        }
        .navigationTitle("Player Comparison")
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .sheet(isPresented: $isShowingPicker1) { PlayerPicker(selection: $viewModel.player1) }
        .sheet(isPresented: $isShowingPicker2) { PlayerPicker(selection: $viewModel.player2) }
    }
    
    // MARK: - Components
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(.appAccent.opacity(0.1))
                    .frame(width: 100, height: 100)
                Image(systemName: "person.2.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.appAccent)
            }
            
            Text("Select two players to see a head-to-head comparison")
                .font(.appHeadline(size: 18))
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 40)
        }
        .padding(.top, 60)
    }
    
    @ViewBuilder
    private func playerSelectionCard(player: Player?, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(.secondarySystemGroupedBackground))
                        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                    
                    if let photo = player?.photo, let url = URL(string: photo) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .clipShape(Circle())
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.appAccent.opacity(0.5))
                            .padding(20)
                    }
                }
                .frame(width: 80, height: 80)
                .padding(4)
                
                VStack(spacing: 2) {
                    Text(player?.name ?? "Add \(label)")
                        .font(.appBodyBold(size: 15))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(player?.role ?? "Select Player")
                        .font(.appCaption(size: 10))
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func comparisonSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.appTitle(size: 22))
                .padding(.horizontal, 4)
            
            VStack(spacing: 16) {
                content()
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.cardStroke, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.02), radius: 10, x: 0, y: 5)
        }
    }
    
    @ViewBuilder
    private func statBar(label: String, val1: Double, val2: Double, lowerIsBetter: Bool = false) -> some View {
        let total = val1 + val2
        // Use a small epsilon to avoid division by zero
        let ratio1 = total > 0 ? val1 / total : 0.0
        let ratio2 = total > 0 ? val2 / total : 0.0
        
        // Colors: P1 -> Yellow, P2 -> Blue
        let p1Color = Color.appYellow
        let p2Color = Color.appAccent // Blue
        
        VStack(spacing: 8) {
            HStack {
                Text(formatValue(val1))
                    .font(.appNumber(size: 15))
                    .fontWeight(.bold)
                    .foregroundColor(p1Color)
                
                Spacer()
                
                Text(label)
                    .font(.appCaption(size: 12))
                    .fontWeight(.bold)
                    .foregroundColor(.secondary.opacity(0.8))
                
                Spacer()
                
                Text(formatValue(val2))
                    .font(.appNumber(size: 15))
                    .fontWeight(.bold)
                    .foregroundColor(p2Color)
            }
            
            GeometryReader { geo in
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(p1Color)
                        .frame(width: total > 0 ? geo.size.width * ratio1 : geo.size.width * 0.5)
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(p2Color)
                        .frame(width: total > 0 ? geo.size.width * ratio2 : geo.size.width * 0.5)
                }
            }
            .frame(height: 6)
        }
    }
    
    private func formatValue(_ val: Double) -> String {
        if val == floor(val) {
            return "\(Int(val))"
        } else {
            return String(format: "%.1f", val)
        }
    }
    

}

// MARK: - Player Picker
struct PlayerPicker: View {
    @Binding var selection: Player?
    @Environment(\.dismiss) var dismiss
    @State private var players: [Player] = []
    @State private var searchText = ""
    @State private var isLoading = false
    
    var filteredPlayers: [Player] {
        if searchText.isEmpty {
            return players
        } else {
            return players.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Loading players...")
                        .font(.appBody(size: 16))
                } else {
                    List(filteredPlayers) { player in
                        Button {
                            selection = player
                            dismiss()
                        } label: {
                            HStack(spacing: 16) {
                                Circle()
                                    .fill(Color.appAccent.opacity(0.1))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Text(String(player.name.prefix(1)))
                                            .foregroundColor(.appAccent)
                                    )
                                
                                VStack(alignment: .leading) {
                                    Text(player.name)
                                        .font(.appHeadline(size: 17))
                                    if let role = player.role {
                                        Text(role)
                                            .font(.appCaption(size: 12))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                Spacer()
                                
                                if selection?.id == player.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.appAccent)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Select Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .task {
                isLoading = true
                let fetchedPlayers = (try? await SupabaseManager.shared.fetchPlayers()) ?? []
                players = fetchedPlayers.sorted { $0.name < $1.name }
                isLoading = false
            }
            .searchable(text: $searchText, prompt: "Search players")
        }
    }
}

#Preview {
    NavigationView {
        ComparisonView()
    }
}
