import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var userViewModel: UserViewModel
    let discount: PaywallDiscount
    let isLastChance: Bool
    @State private var selectedPlan: PricingPlan = .monthly
    @State private var showingPrivacy = false
    @State private var showingTerms = false
    @State private var isPurchasing = false
    @State private var showingRestoreAlert = false
    
    init(userViewModel: UserViewModel, discount: PaywallDiscount = .none, isLastChance: Bool = false) {
        self.userViewModel = userViewModel
        self.discount = discount
        self.isLastChance = isLastChance
    }
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        // Header with close button
                        headerSection
                        
                        // Premium features
                        featuresSection
                        
                        // Pricing plans
                        pricingSection
                        
                        // Benefits list
                        benefitsSection
                        
                        // CTA Button
                        ctaSection
                        
                        // Trial info and legal
                        legalSection
                    }
                    .padding(.horizontal, 20)
                }
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        NotasyonColors.primary.opacity(0.1),
                        NotasyonColors.background
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationBarHidden(true)
        }
        .onAppear {
            // Show trial remaining info
            if let user = userViewModel.currentUser, user.trialDaysRemaining > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(NotasyonColors.secondaryText)
                        .padding(8)
                        .background(NotasyonColors.secondaryBackground)
                        .clipShape(Circle())
                }
            }
            .padding(.top, 8)
            
            VStack(spacing: 12) {
                // NotasyoN Logo
                Image("NotasyoNSplash")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 60)
                
                // Discount badge if available
                if let discountText = discount.displayText {
                    Text(discountText)
                        .font(.notasyonTitle3.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(discount.badgeColor)
                        .cornerRadius(12)
                        .scaleEffect(isLastChance ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: isLastChance)
                }
                
                VStack(spacing: 4) {
                    Text(isLastChance ? "BUNU KAÇIRMA!" : "PREMIUM")
                        .font(.notasyonCallout.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 4)
                        .background(isLastChance ? .red : NotasyonColors.primary)
                        .cornerRadius(12)
                    
                    if discount != .none && !isLastChance {
                        Text("Sınırlı Süre Teklifi!")
                            .font(.notasyonCaption.weight(.medium))
                            .foregroundColor(discount.badgeColor)
                    }
                    
                    if isLastChance {
                        Text("Bu Fırsat Kaçmaz!")
                            .font(.notasyonCaption.weight(.bold))
                            .foregroundColor(.red)
                            .scaleEffect(0.9)
                    }
                }
                
                if let user = userViewModel.currentUser, user.trialDaysRemaining > 0 {
                    Text("\(user.trialDaysRemaining) gün ücretsiz deneme kaldı")
                        .font(.notasyonSubheadline)
                        .foregroundColor(NotasyonColors.warning)
                        .padding(.top, 4)
                }
            }
        }
    }
    
    private var featuresSection: some View {
        VStack(spacing: 16) {
            Text(isLastChance ? "Son Şans!\nBu Fırsatı Kaçırma" : "Sınırsız öğrenme,\nsınırsız başarı")
                .font(.notasyonTitle.weight(.bold))
                .foregroundColor(isLastChance ? .red : NotasyonColors.text)
                .multilineTextAlignment(.center)
                .padding(.top, 20)
            
            if discount != .none {
                Text(discount == .fifty ? 
                     "Özel %50 indirim! Sadece size özel bu büyük fırsat." :
                     "Sınırlı süre %30 indirim! Bu hafta sona eriyor.")
                    .font(.notasyonBody.weight(.medium))
                    .foregroundColor(discount.badgeColor)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            } else {
                Text("Tüm özellikleri aç ve YKS ya da LGS hedeflerin için tam potansiyelini kullan")
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
        }
    }
    
    private var pricingSection: some View {
        VStack(spacing: 12) {
            // Yearly Plan (Most Advantageous)
            PricingCard(
                plan: .yearly,
                discount: discount,
                isSelected: selectedPlan == .yearly,
                onTap: { selectedPlan = .yearly }
            )
            
            // Monthly Plan (Most Popular)
            PricingCard(
                plan: .monthly,
                discount: discount,
                isSelected: selectedPlan == .monthly,
                onTap: { selectedPlan = .monthly }
            )
            
            // Weekly Plan
            PricingCard(
                plan: .weekly,
                discount: discount,
                isSelected: selectedPlan == .weekly,
                onTap: { selectedPlan = .weekly }
            )
        }
        .padding(.vertical, 24)
    }
    
    private var benefitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundColor(NotasyonColors.primary)
                Text("Premium'da neler var:")
                    .font(.notasyonHeadline.weight(.semibold))
                    .foregroundColor(NotasyonColors.text)
                Spacer()
            }
            
            let benefits = [
                "Sınırsız analiz",
                "Detaylı performans raporları",
                "Tüm derslerde premium içerik",
                "İnternetsiz çalışma imkanı",
                "Apple Watch senkronizasyonu"
            ]
            
            ForEach(benefits, id: \.self) { benefit in
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(NotasyonColors.success)
                        .font(.system(size: 16))
                    
                    Text(benefit)
                        .font(.notasyonBody)
                        .foregroundColor(NotasyonColors.text)
                    
                    Spacer()
                }
            }
        }
        .padding(16)
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
        .padding(.vertical, 16)
    }
    
    private var ctaSection: some View {
        VStack(spacing: 12) {
            Button(action: {
                handlePurchase()
            }) {
                HStack {
                    if isPurchasing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text(selectedPlan.ctaText)
                            .font(.notasyonTitle3.weight(.bold))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(NotasyonColors.primary)
                .cornerRadius(16)
            }
            .disabled(isPurchasing)
            
            Button(action: {
                restorePurchases()
            }) {
                Text("Satın Alımları Geri Yükle")
                    .font(.notasyonCallout)
                    .foregroundColor(NotasyonColors.primary)
                    .underline()
            }
            .padding(.top, 8)
        }
        .padding(.vertical, 16)
    }
    
    private var legalSection: some View {
        VStack(spacing: 8) {
            Text("3 gün ücretsiz deneme • Sonrasında \(selectedPlan.price(with: discount))\(selectedPlan.period)")
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Text("Yinelenen ödeme • İstediğin zaman iptal et")
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.tertiaryText)
                .multilineTextAlignment(.center)
            
            HStack(spacing: 16) {
                Button("Gizlilik Politikası") {
                    showingPrivacy = true
                }
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.primary)
                
                Button("Kullanım Koşulları") {
                    showingTerms = true
                }
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.primary)
            }
            .padding(.top, 8)
        }
        .padding(.bottom, 20)
    }
    
    private func handlePurchase() {
        isPurchasing = true
        
        // Simulate purchase process
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isPurchasing = false
            
            // Update user to premium through UserViewModel
            if var user = userViewModel.currentUser {
                user.isPremium = true
                userViewModel.updateUser(user)
                
                // Show success feedback
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                
                dismiss()
            }
        }
    }
    
    private func restorePurchases() {
        showingRestoreAlert = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            showingRestoreAlert = false
        }
    }
}

// MARK: - Pricing Plan Model
enum PricingPlan: CaseIterable {
    case yearly
    case monthly
    case weekly
    
    var title: String {
        switch self {
        case .yearly: return "Yıllık"
        case .monthly: return "Aylık"
        case .weekly: return "Haftalık"
        }
    }
    
    func price(with discount: PaywallDiscount = .none) -> String {
        let basePrice: Double
        switch self {
        case .yearly: basePrice = 1799.99   // %30 indirimli (haftalık fiyattan)
        case .monthly: basePrice = 179.99   // %10 indirimli (haftalık fiyattan)
        case .weekly: basePrice = 49.99
        }
        
        let discountedPrice = basePrice * discount.multiplier
        return "₺\(String(format: "%.2f", discountedPrice))"
    }
    
    func originalPrice() -> String {
        switch self {
        case .yearly: return "₺1799.99"
        case .monthly: return "₺179.99"
        case .weekly: return "₺49.99"
        }
    }
    
    var period: String {
        switch self {
        case .yearly: return "/yıl"
        case .monthly: return "/ay"
        case .weekly: return "/hafta"
        }
    }
    
    func savings(with discount: PaywallDiscount = .none) -> String? {
        switch self {
        case .yearly: 
            let monthlyCost = 179.99 * 12 * discount.multiplier  // Aylık planın 12 katı
            let yearlyCost = 1799.99 * discount.multiplier       // Yıllık plan
            let savings = monthlyCost - yearlyCost
            return savings > 0 ? "₺\(String(format: "%.0f", savings)) tasarruf" : nil
        case .monthly:
            // Haftalık planla karşılaştırma
            let weeklyCost = 49.99 * 4.33 * discount.multiplier  // 4.33 hafta
            let monthlyCost = 179.99 * discount.multiplier        // Aylık plan
            let savings = weeklyCost - monthlyCost
            return savings > 0 ? "₺\(String(format: "%.0f", savings)) tasarruf" : nil
        case .weekly: return nil
        }
    }
    
    var badge: String? {
        switch self {
        case .yearly: return "EN AVANTAJLI"
        case .monthly: return "EN POPÜLER"
        case .weekly: return nil
        }
    }
    
    func weeklyEquivalent(with discount: PaywallDiscount = .none) -> String {
        let baseWeeklyPrice: Double
        switch self {
        case .yearly: baseWeeklyPrice = 1799.99 / 52    // = ~34.61 TL/hafta
        case .monthly: baseWeeklyPrice = 179.99 / 4.33  // = ~41.57 TL/hafta
        case .weekly: baseWeeklyPrice = 49.99           // = 49.99 TL/hafta
        }
        
        let discountedWeekly = baseWeeklyPrice * discount.multiplier
        return "₺\(String(format: "%.2f", discountedWeekly)) haftalık"
    }
    
    var ctaText: String {
        switch self {
        case .yearly: return "3 Günlük Ücretsiz Denemeyi Başlat"
        case .monthly: return "3 Günlük Ücretsiz Denemeyi Başlat"
        case .weekly: return "3 Günlük Ücretsiz Denemeyi Başlat"
        }
    }
}

// MARK: - Paywall Discount System
enum PaywallDiscount {
    case none
    case thirty // 30% off
    case fifty // 50% off
    
    var multiplier: Double {
        switch self {
        case .none: return 1.0
        case .thirty: return 0.7
        case .fifty: return 0.5
        }
    }
    
    var displayText: String? {
        switch self {
        case .none: return nil
        case .thirty: return "%30 İndirim!"
        case .fifty: return "%50 İndirim!"
        }
    }
    
    var badgeColor: Color {
        switch self {
        case .none: return .clear
        case .thirty: return .orange
        case .fifty: return .red
        }
    }
}

// MARK: - Pricing Card Component
struct PricingCard: View {
    let plan: PricingPlan
    let discount: PaywallDiscount
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // Badge for yearly plan
                if let badge = plan.badge {
                    HStack {
                        Spacer()
                        Text(badge)
                            .font(.notasyonCaption.weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(NotasyonColors.primary)
                            .cornerRadius(8)
                        Spacer()
                    }
                    .padding(.top, -8)
                }
                
                // Title and pricing
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(plan.title)
                            .font(.notasyonHeadline.weight(.semibold))
                            .foregroundColor(NotasyonColors.text)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            // Show discounted price
                            Text(plan.price(with: discount))
                                .font(.notasyonTitle2.weight(.bold))
                                .foregroundColor(NotasyonColors.text)
                            
                            Text(plan.period)
                                .font(.notasyonCallout)
                                .foregroundColor(NotasyonColors.secondaryText)
                            
                            // Show original price crossed out if discounted
                            if discount != .none {
                                Text(plan.originalPrice())
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                    .strikethrough()
                            }
                        }
                        
                        Text(plan.weeklyEquivalent(with: discount))
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.tertiaryText)
                        
                        if let savings = plan.savings(with: discount) {
                            Text(savings)
                                .font(.notasyonCaption.weight(.medium))
                                .foregroundColor(NotasyonColors.success)
                        }
                    }
                    
                    Spacer()
                    
                    // Selection indicator
                    ZStack {
                        Circle()
                            .stroke(isSelected ? NotasyonColors.primary : NotasyonColors.tertiaryText, lineWidth: 2)
                            .frame(width: 24, height: 24)
                        
                        if isSelected {
                            Circle()
                                .fill(NotasyonColors.primary)
                                .frame(width: 14, height: 14)
                        }
                    }
                }
                .padding()
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(NotasyonColors.secondaryBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? NotasyonColors.primary : Color.clear, lineWidth: 2)
                )
        )
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    PaywallView(userViewModel: UserViewModel(), discount: .none, isLastChance: false)
}

