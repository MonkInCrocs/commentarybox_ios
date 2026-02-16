import SwiftUI
import AudioToolbox

struct FactsView: View {
    @StateObject private var viewModel = InsightsViewModel()
    @State private var currentIndex = 0
    // Animation states
    
    // Animation states
    @State private var degree: Double = 0
    @State private var isFlipping = false

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            
            if viewModel.isLoading {
                LoadingView(message: "Loading Facts...")
                    .tint(.white)
            } else if let error = viewModel.activeError {
                ErrorView(error: error) {
                    Task { await viewModel.fetchFacts() }
                }
            } else if viewModel.facts.isEmpty {
                EmptyStateView(
                    title: "No Facts Available",
                    message: "We're gathering the most interesting cricket facts for you. Stay tuned!",
                    icon: "lightbulb.slash"
                )
            } else {
                VStack(spacing: 0) {
                    Spacer()
                    
                    // MARK: - Fact Card
                    FactCard(fact: viewModel.facts[currentIndex])
                        .rotation3DEffect(
                            .degrees(degree),
                            axis: (x: 0, y: 1, z: 0)
                        )
                        .gesture(
                            DragGesture()
                                .onEnded { value in
                                    let horizontalSwipe = value.translation.width
                                    if horizontalSwipe > 50 {
                                        navigate(direction: -1) // Swipe Right -> Prev
                                    } else if horizontalSwipe < -50 {
                                        navigate(direction: 1) // Swipe Left -> Next
                                    }
                                }
                        )
                    
                    // MARK: - Navigation
                    HStack(spacing: 80) {
                        Button {
                            navigate(direction: -1)
                        } label: {
                            Image(systemName: "arrow.left")
                                .font(.title.bold())
                                .foregroundColor(.adaptiveText)
                        }
                        .disabled(currentIndex == 0 || isFlipping)
                        .opacity(currentIndex == 0 ? 0.3 : 1)
                        
                        Button {
                            navigate(direction: 1)
                        } label: {
                            Image(systemName: "arrow.right")
                                .font(.title.bold())
                                .foregroundColor(.adaptiveText)
                        }
                        .disabled(currentIndex == viewModel.facts.count - 1 || isFlipping)
                        .opacity(currentIndex == viewModel.facts.count - 1 ? 0.3 : 1)
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 40)
                    
                    AdBannerView()
                        .frame(height: 50)
                        .padding(.bottom, 8)
                    
                    Spacer(minLength: 20)
                }
            }
        }
        .navigationTitle("Facts")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            await viewModel.fetchFacts()
        }
    }
    


    private func navigate(direction: Int) {
        guard !isFlipping else { return }
        let nextIndex = currentIndex + direction
        guard nextIndex >= 0 && nextIndex < viewModel.facts.count else { return }
        
        // Haptic Feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // System Sound (Tock)
        AudioServicesPlaySystemSound(1104)
        
        isFlipping = true
        
        // Classic flip animation
        withAnimation(.easeIn(duration: 0.25)) {
            degree = 90 * Double(direction)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            currentIndex = nextIndex
            degree = -90 * Double(direction)
            
            withAnimation(.easeOut(duration: 0.25)) {
                degree = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                isFlipping = false
            }
        }
    }
    

    

}

struct FactCard: View {
    let fact: Fact
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image Section
            ZStack {
                Color.randomSVGGradient()
                    .mask(
                        Image(assetName(for: fact.type))
                            .resizable()
                            .scaledToFit()
                            .padding(55)
                    )
            }
            .frame(height: 300)
            .frame(maxWidth: .infinity)
            .background(Color.adaptiveCardBackground.opacity(0.3))
            
            // Content Section
            VStack(alignment: .center, spacing: 20) {
                Text(fact.fact ?? "N/A")
                    .font(.appTitle(size: 20))
                    .foregroundColor(.adaptiveText)
                    .multilineTextAlignment(.center)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
                
                if let type = fact.type {
                    Text(type.capitalized)
                        .font(.appCaption(size: 13).bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.appAccent.opacity(0.2))
                        .foregroundColor(.appAccent)
                        .clipShape(Capsule())
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.adaptiveCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardStroke, lineWidth: 1)
        )
        .frame(width: 350)
    }
    
    private func assetName(for type: String?) -> String {
        guard let type = type?.lowercased() else { return "Fast Facts" }
        
        if type.contains("batting") { return "batting" }
        if type.contains("bowling") { return "Bowling" }
        if type.contains("stadium") { return "Stadium" }
        if type.contains("player") || type.contains("legend") { return "Legends" }
        if type.contains("world cup") { return "World Cup " }
        if type.contains("ipl") { return "IPL" }
        if type.contains("historic") || type.contains("match") { return "Historic" }
        if type.contains("equipment") || type.contains("rule") || type.contains("terminology") { return "equipment" }
        if type.contains("unique") || type.contains("record") { return "unique" }
        
        return "Fast Facts"
    }
}


#Preview {
    NavigationView {
        FactsView()
    }
}
