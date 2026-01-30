import SwiftUI

struct RulesView: View {

    @StateObject private var viewModel = InsightsViewModel()

    var body: some View {
        Group {
            if viewModel.isLoading {
                LoadingView(message: "Loading rules...")
            } else if let error = viewModel.errorMessage {
                ErrorView(message: error) {
                    Task { await viewModel.fetchRules() }
                }
            } else if viewModel.rules.isEmpty {
                EmptyStateView(title: "No rules available", systemImage: "book.closed")
            } else {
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
