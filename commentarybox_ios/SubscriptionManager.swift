import Foundation
import RevenueCat
import Combine

class SubscriptionManager: NSObject, ObservableObject {
    static let shared = SubscriptionManager()
    
    @Published var isPremium: Bool = false
    
    override init() {
        super.init()
        // Initial check
        checkSubscriptionStatus()
        
        // Listen for customer info updates
        Purchases.shared.delegate = self
    }
    
    func checkSubscriptionStatus() {
        Purchases.shared.getCustomerInfo { [weak self] (customerInfo, error) in
            self?.updatePremiumStatus(with: customerInfo)
        }
    }
    
    private func updatePremiumStatus(with customerInfo: CustomerInfo?) {
        DispatchQueue.main.async {
            // Check if the "premium" entitlement is active
            if let customerInfo = customerInfo {
                self.isPremium = customerInfo.entitlements.all["premium"]?.isActive == true
                print("Subscription status updated: isPremium = \(self.isPremium)")
            } else {
                self.isPremium = false
            }
        }
    }
}

extension SubscriptionManager: PurchasesDelegate {
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        updatePremiumStatus(with: customerInfo)
    }
}
