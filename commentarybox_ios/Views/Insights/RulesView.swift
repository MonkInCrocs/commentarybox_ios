import SwiftUI

struct RulesView: View {

    @StateObject private var viewModel = InsightsViewModel()

    var body: some View {
        Group {
            if viewModel.isLoading {
                LoadingView(message: "Loading rules...")
            } else if let error = viewModel.activeError {
                ErrorView(error: error) {
                    Task { await viewModel.fetchRules() }
                }
            } else if viewModel.rules.isEmpty {
                EmptyStateView(
                    title: "No Rules Available",
                    message: "We'll add the latest cricket rules here soon. Check back later!",
                    icon: "book.closed"
                )
            } else {
                VStack(spacing: 0) {
                    List(viewModel.rules) { rule in
                        VStack(alignment: .leading, spacing: 8) {
                            if let title = rule.title {
                                Text(title)
                                    .font(.appHeadline(size: 18))
                            }
                            if let desc = rule.description {
                                Text(desc)
                                    .font(.appBody(size: 15))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    
                    AdBannerView()
                        .frame(height: 50)
                        .padding(.vertical, 8)
                }
            }
        }
        .navigationTitle("Rules")
        .task {
            await viewModel.fetchRules()
        }
    }
}

#Preview {
    NavigationView {
        RulesView()
    }
}
