//
//  ATTConsent.swift
//  commentarybox_ios
//

import AppTrackingTransparency
import AdSupport
import GoogleMobileAds

struct ATTConsent {
    static func requestTracking() {
        // Delay the request slightly to ensure the app is in the foreground
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            ATTrackingManager.requestTrackingAuthorization { status in
                switch status {
                case .authorized:
                    print("ATT Authorized")
                case .denied:
                    print("ATT Denied")
                case .notDetermined:
                    print("ATT Not Determined")
                case .restricted:
                    print("ATT Restricted")
                @unknown default:
                    print("ATT Unknown Status")
                }
                
                // Start AdMob after consent flow
                MobileAds.shared.start(completionHandler: nil)
            }
        }
    }
}
