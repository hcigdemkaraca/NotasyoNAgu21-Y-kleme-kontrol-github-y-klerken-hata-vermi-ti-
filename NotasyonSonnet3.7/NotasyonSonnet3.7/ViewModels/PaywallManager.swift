import Foundation
import SwiftUI
import Combine

class PaywallManager: ObservableObject {
    @Published var shouldShowPaywall = false
    @Published var currentDiscount: PaywallDiscount = .none
    @Published var isLastChance = false
    
    private var userViewModel: UserViewModel
    private var cancellables = Set<AnyCancellable>()
    private var onboardingTimer: Timer?
    private var dismissCount = 0
    private var hasShownInitialPaywall = false
    private var hasCompletedFunnel = false
    
    // User activity tracking
    private var lastActivityTime = Date()
    private var activityTimer: Timer?
    
    init(userViewModel: UserViewModel) {
        self.userViewModel = userViewModel
        startActivityMonitoring()
    }
    
    // MARK: - Activity Monitoring
    
    private func startActivityMonitoring() {
        // Start timer to show paywall after 1 minute of browsing
        onboardingTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: false) { [weak self] _ in
            self?.showInitialPaywall()
        }
        
        // Track user activity to show paywall after extended use
        activityTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.checkUserActivity()
        }
    }
    
    private func showInitialPaywall() {
        guard !hasShownInitialPaywall else { return }
        guard let user = userViewModel.currentUser, !user.isPremium else { return }
        
        hasShownInitialPaywall = true
        currentDiscount = .none
        isLastChance = false
        shouldShowPaywall = true
    }
    
    private func checkUserActivity() {
        // Don't show automatic paywall after funnel is completed
        // User must manually request premium upgrade
        if hasCompletedFunnel {
            return
        }
        
        let timeSinceLastActivity = Date().timeIntervalSince(lastActivityTime)
        
        // Show paywall after 3 minutes of inactivity (only before funnel completion)
        if timeSinceLastActivity > 180 && !hasShownInitialPaywall {
            showInitialPaywall()
        }
    }
    
    // MARK: - Paywall Funnel Logic
    
    func handlePaywallDismiss() {
        dismissCount += 1
        shouldShowPaywall = false
        
        switch dismissCount {
        case 1:
            // First dismiss: Show 30% discount after 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                self.showDiscountPaywall()
            }
            
        case 2:
            // Second dismiss: Show 50% "Last Chance" after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.showLastChancePaywall()
            }
            
        case 3:
            // Third dismiss: Complete funnel, stop showing automatic paywalls
            hasCompletedFunnel = true
            stopAutomaticPaywalls()
            print("🔧 DEBUG: Paywall funnel completed - no more automatic paywalls will be shown")
            print("🔧 DEBUG: User can only access paywall via 'Premium'a Geç' button with 30% discount")
            
        default:
            // Don't show any more automatic paywalls after funnel completion
            print("⚠️ DEBUG: Funnel completed - ignoring automatic paywall triggers")
            break
        }
    }
    
    private func showDiscountPaywall() {
        guard let user = userViewModel.currentUser, !user.isPremium else { return }
        
        currentDiscount = .thirty
        isLastChance = false
        shouldShowPaywall = true
    }
    
    private func showLastChancePaywall() {
        guard let user = userViewModel.currentUser, !user.isPremium else { return }
        
        currentDiscount = .fifty
        isLastChance = true
        shouldShowPaywall = true
    }
    
    private func showDiscountedPaywall() {
        guard let user = userViewModel.currentUser, !user.isPremium else { return }
        
        currentDiscount = .thirty
        isLastChance = false
        shouldShowPaywall = true
    }
    
    private func stopAutomaticPaywalls() {
        // Stop all automatic paywall triggers
        onboardingTimer?.invalidate()
        activityTimer?.invalidate()
        resetActivityTimer()
    }
    
    // MARK: - Activity Tracking
    
    func recordUserActivity() {
        lastActivityTime = Date()
    }
    
    private func resetActivityTimer() {
        lastActivityTime = Date()
    }
    
    // MARK: - Manual Paywall Triggers
    
    func showPaywallForPremiumFeature() {
        // Show appropriate paywall based on funnel state
        guard let user = userViewModel.currentUser, !user.isPremium else { return }
        
        if hasCompletedFunnel || user.isTrialExpired {
            // Always show 30% discount for premium feature access after funnel completion or trial expiry
            print("🎯 DEBUG: Premium feature paywall - showing 30% discount")
            showDiscountedPaywall()
        } else {
            // Show normal paywall if funnel not completed and trial still active
            print("🎯 DEBUG: Premium feature paywall - showing normal paywall")
            currentDiscount = .none
            isLastChance = false
            shouldShowPaywall = true
        }
    }
    
    func showManualPaywall() {
        // Manual paywall request from user (e.g., "Premiuma Geç" button)
        guard let user = userViewModel.currentUser, !user.isPremium else { return }
        
        if hasCompletedFunnel || user.isTrialExpired {
            // Always show 30% discount for:
            // 1. Manual requests after funnel completion
            // 2. Trial expired users
            print("🎯 DEBUG: Manual paywall - showing 30% discount (funnel completed: \(hasCompletedFunnel), trial expired: \(user.isTrialExpired))")
            currentDiscount = .thirty
            isLastChance = false
        } else {
            // Show normal paywall if funnel not completed and trial still active
            print("🎯 DEBUG: Manual paywall - showing normal paywall (funnel not completed, trial active)")
            currentDiscount = .none
            isLastChance = false
        }
        shouldShowPaywall = true
    }
    
    func showPaywallForTrialExpired() {
        // Always show 30% discount for trial expired users
        currentDiscount = .thirty
        isLastChance = false
        shouldShowPaywall = true
        
        // Reset funnel state for trial expired users
        // They should get the discount opportunity
        if hasCompletedFunnel {
            print("🔧 DEBUG: Trial expired - showing 30% discount paywall even after funnel completion")
        }
    }
    
    // MARK: - Purchase Handling
    
    func handleSuccessfulPurchase() {
        shouldShowPaywall = false
        onboardingTimer?.invalidate()
        activityTimer?.invalidate()
        dismissCount = 0
        hasShownInitialPaywall = true
        hasCompletedFunnel = false
    }
    
    // MARK: - Reset Functions
    
    func resetFunnel() {
        dismissCount = 0
        hasShownInitialPaywall = false
        hasCompletedFunnel = false
        currentDiscount = .none
        isLastChance = false
        shouldShowPaywall = false
    }
    
    deinit {
        onboardingTimer?.invalidate()
        activityTimer?.invalidate()
    }
}

// MARK: - Paywall Trigger Reasons
enum PaywallTriggerReason {
    case onboarding          // 1 minute after app start
    case premiumFeature      // Trying to access premium feature
    case trialExpired       // Trial period ended
    case inactivity         // After user inactivity (post-funnel)
    case manual             // Manually triggered
}

// MARK: - Extensions for Convenience
extension PaywallManager {
    var paywallTitle: String {
        switch (currentDiscount, isLastChance) {
        case (.none, false):
            return "Premium'a Geç"
        case (.thirty, false):
            return "Özel İndirim!"
        case (.fifty, true):
            return "BUNU KAÇIRMA!"
        case (.fifty, false):
            return "Büyük İndirim!"
        default:
            return "Premium'a Geç"
        }
    }
    
    var paywallSubtitle: String {
        switch currentDiscount {
        case .none:
            return "Tüm özelliklerle YKS/LGS hedeflerine ulaş"
        case .thirty:
            return "Sınırlı süre! %30 indirimle premium özellikler"
        case .fifty:
            return "Son şans! %50 indirimle tüm premium özellikler"
        }
    }
}
