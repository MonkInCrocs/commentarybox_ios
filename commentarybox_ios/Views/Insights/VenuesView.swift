import SwiftUI
import AudioToolbox

struct VenuesView: View {

    @StateObject private var viewModel = InsightsViewModel()
    @State private var currentIndex = 0
    
    // Animation states
    @State private var degree: Double = 0
    @State private var isFlipping = false
    @State private var targetIndex = 0

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            
            if viewModel.isLoading {
                LoadingView(message: "Loading Venues...")
                    .tint(.white)
            } else if let error = viewModel.activeError {
                ErrorView(error: error) {
                    Task { await viewModel.fetchVenues() }
                }
            } else if viewModel.venues.isEmpty {
                EmptyStateView(
                    title: "No Venues Available",
                    message: "We couldn't find any cricket stadiums. They'll appear here once added to our list.",
                    icon: "mappin.slash"
                )
            } else {
                VStack(spacing: 0) {
                    Spacer()
                    
                    // MARK: - Venue Card
                    VenueCard(venue: viewModel.venues[currentIndex])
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
                        .disabled(currentIndex == viewModel.venues.count - 1 || isFlipping)
                        .opacity(currentIndex == viewModel.venues.count - 1 ? 0.3 : 1)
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
        .navigationTitle("Venues")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            await viewModel.fetchVenues()
        }
    }
    
    private func navigate(direction: Int) {
        guard !isFlipping else { return }
        let nextIndex = currentIndex + direction
        guard nextIndex >= 0 && nextIndex < viewModel.venues.count else { return }
        
        // Haptic Feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // System Sound (Tock)
        AudioServicesPlaySystemSound(1104)
        
        isFlipping = true
        
        // Smother flip: Rotate to 90, swap content, rotate back from -90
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

struct VenueCard: View {
    let venue: Venue
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image Section
            ZStack {
                if let urlString = venue.image, let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(height: 250)
                                .frame(maxWidth: .infinity)
                        case .success(let image):
                            image.resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 250)
                                .frame(maxWidth: .infinity)
                        case .failure:
                            defaultStadiumView
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    defaultStadiumView
                }
            }
            .frame(width: 350, height: 250)
            .clipped()
            // Content Section
            VStack(alignment: .leading, spacing: 12) {
                Text(venue.name ?? "Unknown Venue")
                    .font(.appTitle(size: 22))
                    .foregroundColor(.adaptiveText)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack {
                    Text("\(venue.city ?? "N/A") • \(venue.country ?? "N/A")")
                        .font(.appBody(size: 15))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                if let capacity = venue.capacity {
                    Text("Capacity: \(capacity.formatted())")
                        .font(.appNumber(size: 13))
                        .foregroundColor(.secondary)
                }
                
                if let description = venue.description {
                    Text(description)
                        .font(.appBody(size: 15))
                        .foregroundColor(.appAccent)
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(24)
            .frame(width: 350, alignment: .leading)
            
            Spacer(minLength: 0)
        }
        .frame(width: 350, height: 480)
        .background(Color.adaptiveCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardStroke, lineWidth: 1)
        )
    }

    private var defaultStadiumView: some View {
        Color.randomSVGGradient()
            .mask(
                Image("Stadium")
                    .resizable()
                    .scaledToFit()
                    .padding(55)
            )
            .frame(height: 250)
            .frame(maxWidth: .infinity)
    }
}


#Preview {
    NavigationView {
        VenuesView()
    }
}
