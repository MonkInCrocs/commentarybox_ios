//
//  InterstitialView.swift
//  commentarybox_ios
//

import GoogleMobileAds
import SwiftUI
import Combine

@MainActor
class InterstitialAdLoader: NSObject, ObservableObject, FullScreenContentDelegate {
    static let shared = InterstitialAdLoader()
    
    @Published var interstitial: InterstitialAd?
    private var lastAdShowTime: Date?
    
    #if DEBUG
    private let adUnitID = "ca-app-pub-3940256099942544/4411468910" // test
    #else
    private let adUnitID = "ca-app-pub-6674208206430163/7974210706"
    #endif
    
    override init() {
        super.init()
        loadAd()
    }
    
    func loadAd() {
        if SubscriptionManager.shared.isPremium { return }
        if interstitial != nil { return } // Already loading or loaded
        
        let request = Request()
        // The completion handler is nonisolated and escaping
        InterstitialAd.load(with: adUnitID, request: request) { ad, error in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if let error = error {
                    print("Failed to load interstitial ad with error: \(error.localizedDescription)")
                    return
                }
                self.interstitial = ad
                self.interstitial?.fullScreenContentDelegate = self
            }
        }
    }
    
    func showAdWithCooldown(interval: TimeInterval = 300) {
        if SubscriptionManager.shared.isPremium { return }
        
        if let lastShow = lastAdShowTime {
            let elapsed = Date().timeIntervalSince(lastShow)
            if elapsed < interval {
                print("Ad cooldown in effect: \(Int(interval - elapsed))s remaining")
                return
            }
        }
        
        showAd()
    }
    
    func showAd() {
        if SubscriptionManager.shared.isPremium { 
            print("User is premium, not showing interstitial")
            return 
        }
        
        if let ad = interstitial {
            if let root = getRootViewController() {
                ad.present(from: root)
                lastAdShowTime = Date()
            }
        } else {
            print("Ad wasn't ready")
            loadAd() // Try to load for next time
        }
    }
    
    private func getRootViewController() -> UIViewController? {
        guard let screen = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return nil
        }
        return screen.windows.first { $0.isKeyWindow }?.rootViewController
    }
    
    // MARK: - FullScreenContentDelegate
    
    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            self.interstitial = nil
            self.loadAd() // Load the next one
        }
    }
    
    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad failed to present full screen content with error: \(error.localizedDescription)")
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            self.interstitial = nil
            self.loadAd() // Try again
        }
    }
}
