//
//  MiniChallengesView.swift
//  commentarybox_ios
//
//  Created by Atharv on 28/01/26.
//

import SwiftUI

struct MiniChallengesView: View {
    @StateObject private var viewModel = InsightsViewModel()
    @State private var selectedCategory: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // MARK: - Scoreboard
                VStack(alignment: .leading, spacing: 12) {
                    Text("Top Challengers")
                        .font(.appHeadline(size: 20))
                        .padding(.horizontal)
                    
                    if viewModel.leaderboard.isEmpty && !viewModel.isLoading {
                        Text("No scores yet")
                            .font(.appBody(size: 15))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(viewModel.leaderboard) { entry in
                                    LeaderboardCard(entry: entry)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                
                // MARK: - Categories Grid
                if viewModel.isLoading {
                    ProgressView()
                        .padding()
                } else if let error = viewModel.activeError {
                    ErrorView(error: error) {
                        Task { await viewModel.fetchChallengesData() }
                    }
                    .padding()
                } else if viewModel.categories.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.secondary.opacity(0.5))
                        Text("No challenges available")
                            .font(.appHeadline(size: 18))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 50)
                } else {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Categories")
                            .font(.appTitle(size: 24))
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            ForEach(viewModel.categories, id: \.self) { category in
                                CategoryCard(
                                    category: category,
                                    score: viewModel.categoryData[category]?.score ?? 0,
                                    total: viewModel.categoryData[category]?.total ?? 0
                                )
                                .onTapGesture {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer(minLength: 20)
            }
        }
        .navigationTitle("Mini Challenges")
        .navigationDestination(item: $selectedCategory) { category in
            ChallengeCategoryView(category: category)
        }
        .task {
            await viewModel.fetchChallengesData()
        }
        .refreshable {
            await viewModel.fetchChallengesData()
        }
    }
}

// MARK: - Category Card
struct CategoryCard: View {
    let category: String
    let score: Int
    let total: Int
    
    var body: some View {
        VStack(spacing: 12) {
            categoryIcon
            
            Text(category)
                .font(.appHeadline(size: 17))
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            Spacer(minLength: 0)
            
            HStack(spacing: 4) {
                Text("\(score)/\(total)")
                    .font(.appNumber(size: 16))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 130)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardStroke, lineWidth: 1)
        )
    }
    
    private var categoryIcon: some View {
        let assetName = getAssetName(category)
        if !assetName.isEmpty {
            return AnyView(
                Color.randomSVGGradient()
                    .mask(
                        Image(assetName)
                            .resizable()
                            .scaledToFit()
                    )
                    .frame(width: 36, height: 36)
            )
        } else {
            return AnyView(
                Image(systemName: systemIconName)
                    .font(.system(size: 28))
                    .foregroundStyle(.appAccent)
            )
        }
    }
    
    private func getAssetName(_ name: String) -> String {
        let n = name.lowercased()
        if n.contains("bowling type") { return "Bowling" }
        if n.contains("cricket terminology") { return "equipment" }
        if n.contains("format rules") { return "unique" }
        if n.contains("famous records") { return "Famous Records" }
        if n.contains("historical moments") { return "Historic" }
        if n.contains("match the stadium") { return "Stadium" }
        if n.contains("player nickname") { return "Player " }
        if n.contains("player stats") { return "Legends" }
        if n.contains("rule scenarios") { return "Rules" }
        if n.contains("team trivia") { return "Team" }
        
        switch n {
        case "ipp", "ipl": return "IPL"
        case "batting": return "batting"
        case "fast facts": return "Fast Facts"
        case "natonal teams": return "Natonal Teams"
        default: return ""
        }
    }
    
    private var systemIconName: String {
        switch category.lowercased() {
        case "rules": return "book.fill"
        case "history": return "clock.fill"
        case "players": return "person.3.fill"
        case "records": return "chart.bar.fill"
        case "teams": return "flag.fill"
        default: return "questionmark.circle.fill"
        }
    }
}

// MARK: - Leaderboard Card
struct LeaderboardCard: View {
    let entry: LeaderboardEntry
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Text("\(entry.rank)")
                    .font(.appNumber(size: 18))
                    .foregroundColor(rankColor)
            }
            
            Text(entry.userName)
                .font(.appCaption(size: 13).bold())
                .lineLimit(1)
            
            Text("\(entry.score)")
                .font(.appNumber(size: 12))
                .foregroundStyle(.secondary)
        }
        .frame(width: 100)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardStroke, lineWidth: 1)
        )
    }
    
    private var rankColor: Color {
        switch entry.rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .brown
        default: return .appAccent
        }
    }
}

#Preview {
    NavigationStack {
        MiniChallengesView()
    }
}
