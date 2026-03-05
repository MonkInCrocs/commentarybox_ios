//
//  BannerView.swift
//  commentarybox_ios
//

import SwiftUI
import GoogleMobileAds

struct AdBannerView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    
    var body: some View {
        if !subscriptionManager.isPremium {
            BannerViewControllerRepresentable()
        }
    }
}

struct BannerViewControllerRepresentable: UIViewControllerRepresentable {
    @State private var viewWidth: CGFloat = .zero
    
    #if DEBUG
    private let adUnitID = "ca-app-pub-3940256099942544/2934735716" // test
    #else
    private let adUnitID = "ca-app-pub-6674208206430163/4147081109"
    #endif
    
    func makeUIViewController(context: Context) -> UIViewController {
        let bannerViewController = UIViewController()
        let bannerView = BannerView(adSize: AdSizeBanner)
        
        bannerView.adUnitID = adUnitID
        bannerView.rootViewController = bannerViewController
        bannerView.delegate = context.coordinator
        
        bannerViewController.view.addSubview(bannerView)
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: bannerViewController.view.centerXAnchor),
            bannerView.bottomAnchor.constraint(equalTo: bannerViewController.view.bottomAnchor)
        ])
        
        bannerView.load(Request())
        
        return bannerViewController
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, BannerViewDelegate {
        var parent: BannerViewControllerRepresentable
        
        init(_ parent: BannerViewControllerRepresentable) {
            self.parent = parent
        }
        
        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
          print("bannerViewDidReceiveAd")
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
          print("bannerView:didFailToReceiveAdWithError: \(error.localizedDescription)")
        }
    }
}
