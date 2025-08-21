import Foundation
import SwiftUI
import Combine

class PremiumViewModel: ObservableObject {
    @Published var isPremium: Bool = false
    @Published var isTrialActive: Bool = false
    @Published var trialDaysRemaining: Int = 0
    @Published var showPaywall: Bool = false
    
    private var userViewModel: UserViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // Paywall funnel manager
    @Published var paywallManager: PaywallManager
    
    init(userViewModel: UserViewModel) {
        self.userViewModel = userViewModel
        self.paywallManager = PaywallManager(userViewModel: userViewModel)
        
        // Subscribe to user changes
        userViewModel.$currentUser
            .sink { [weak self] user in
                self?.updatePremiumStatus(for: user)
            }
            .store(in: &cancellables)
        
        // Subscribe to paywall manager changes
        paywallManager.$shouldShowPaywall
            .sink { [weak self] shouldShow in
                self?.showPaywall = shouldShow
            }
            .store(in: &cancellables)
        
        // Check trial status daily
        startTrialMonitoring()
    }
    
    private func updatePremiumStatus(for user: User?) {
        guard let user = user else {
            isPremium = false
            isTrialActive = false
            trialDaysRemaining = 0
            return
        }
        
        isPremium = user.isPremium
        trialDaysRemaining = user.trialDaysRemaining
        isTrialActive = trialDaysRemaining > 0
        
        // Show paywall if trial expired and not premium
        if user.isTrialExpired && !user.isPremium {
            paywallManager.showPaywallForTrialExpired()
        }
    }
    
    private func startTrialMonitoring() {
        // Check trial status every day
        Timer.scheduledTimer(withTimeInterval: 86400, repeats: true) { [weak self] _ in
            self?.checkTrialStatus()
        }
    }
    
    func checkTrialStatus() {
        guard let user = userViewModel.currentUser else { return }
        
        if user.isTrialExpired && !user.isPremium {
            DispatchQueue.main.async {
                self.paywallManager.showPaywallForTrialExpired()
            }
        }
    }
    
    func purchasePremium() {
        // Simulate purchase - in real app, integrate with StoreKit
        guard var user = userViewModel.currentUser else { return }
        
        user.isPremium = true
        userViewModel.updateUser(user)
        
        DispatchQueue.main.async {
            self.paywallManager.handleSuccessfulPurchase()
            self.isPremium = true
        }
    }
    
    func dismissPaywall() {
        paywallManager.handlePaywallDismiss()
    }
    
    func canAccessPremiumFeature() -> Bool {
        return isPremium || isTrialActive
    }
    
    func showUpgradePrompt() {
        paywallManager.showManualPaywall()
    }
    
    func showPremiumFeaturePrompt() {
        paywallManager.showPaywallForPremiumFeature()
    }
    
    // MARK: - Feature Access Control
    
    func canAccessAnalytics() -> Bool {
        return canAccessPremiumFeature()
    }
    
    func canAccessAICoach() -> Bool {
        return canAccessPremiumFeature()
    }
    
    func canAddUnlimitedTests() -> Bool {
        return canAccessPremiumFeature()
    }
    
    func canAccessDetailedReports() -> Bool {
        return canAccessPremiumFeature()
    }
    
    func canSyncWithWatch() -> Bool {
        return canAccessPremiumFeature()
    }
    
    func canUseOfflineMode() -> Bool {
        return canAccessPremiumFeature()
    }
}

// MARK: - Premium Feature Wrapper View
struct PremiumFeatureWrapper<Content: View>: View {
    @ObservedObject var premiumViewModel: PremiumViewModel
    let requiredForFeature: Bool
    let content: Content
    
    init(
        premiumViewModel: PremiumViewModel,
        requiredForFeature: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.premiumViewModel = premiumViewModel
        self.requiredForFeature = requiredForFeature
        self.content = content()
    }
    
    var body: some View {
        Group {
            if !requiredForFeature || premiumViewModel.canAccessPremiumFeature() {
                content
            } else {
                premiumLockedView
            }
        }
    }
    
    private var premiumLockedView: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 40))
                .foregroundColor(NotasyonColors.primary)
            
            Text("Premium Özellik")
                .font(.notasyonHeadline.weight(.bold))
                .foregroundColor(NotasyonColors.text)
            
            Text("Bu özelliğe erişim için Premium'a geçin")
                .font(.notasyonBody)
                .foregroundColor(NotasyonColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Button("Premium'a Geç") {
                premiumViewModel.showPremiumFeaturePrompt()
            }
            .font(.notasyonCallout.weight(.semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(NotasyonColors.primary)
            .cornerRadius(12)
        }
        .padding(40)
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
}

// MARK: - Trial Banner Component
struct TrialBannerView: View {
    @ObservedObject var premiumViewModel: PremiumViewModel
    
    var body: some View {
        if premiumViewModel.isTrialActive && !premiumViewModel.isPremium {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ücretsiz Deneme")
                        .font(.notasyonCaption.weight(.semibold))
                        .foregroundColor(NotasyonColors.primary)
                    
                    Text("\(premiumViewModel.trialDaysRemaining) gün kaldı")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                }
                
                Spacer()
                
                Button("Premium'a Geç") {
                    premiumViewModel.showUpgradePrompt()
                }
                .font(.notasyonCaption.weight(.medium))
                .foregroundColor(NotasyonColors.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(NotasyonColors.primary.opacity(0.1))
                .cornerRadius(8)
            }
            .padding(12)
            .background(NotasyonColors.primary.opacity(0.05))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(NotasyonColors.primary.opacity(0.2), lineWidth: 1)
            )
        }
    }
}
