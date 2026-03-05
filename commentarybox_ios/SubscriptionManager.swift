import Foundation
import RevenueCat
import Combine

class SubscriptionManager: NSObject, ObservableObject {
    static let shared = SubscriptionManager()
    
    @Published var isPremium: Bool = false
    
    override init() {
        super.init()
    }
    
    func setup() {
        // Initial check
        checkSubscriptionStatus()
        
        // Listen for customer info updates
        Purchases.shared.delegate = self
    }
    
    func checkSubscriptionStatus() {
        guard Purchases.isConfigured else {
            print("⚠️ [SubscriptionManager] Purchases not configured yet. Skipping status check.")
            return
        }
        
        Purchases.shared.getCustomerInfo { [weak self] (customerInfo, error) in
            self?.updatePremiumStatus(with: customerInfo)
        }
    }
    
    private func updatePremiumStatus(with customerInfo: CustomerInfo?) {
        DispatchQueue.main.async {
            // Check if the "premium" entitlement is active
            if let customerInfo = customerInfo {
                let newStatus = customerInfo.entitlements.all["premium"]?.isActive == true
                if newStatus != self.isPremium {
                    self.isPremium = newStatus
                    Task {
                        await SupabaseManager.shared.updatePremiumStatus(isPremium: newStatus)
                    }
                }
                print("Subscription status updated: isPremium = \(self.isPremium)")
            } else {
                if self.isPremium {
                    self.isPremium = false
                    Task {
                        await SupabaseManager.shared.updatePremiumStatus(isPremium: false)
                    }
                }
            }
        }
    }
}

extension SubscriptionManager: PurchasesDelegate {
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        updatePremiumStatus(with: customerInfo)
    }
}
