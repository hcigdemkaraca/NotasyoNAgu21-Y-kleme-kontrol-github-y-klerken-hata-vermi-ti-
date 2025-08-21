import SwiftUI

struct MainTabView: View {
    @StateObject private var userViewModel = UserViewModel()
    @StateObject private var studyPlanViewModel = StudyPlanViewModel()
    @StateObject private var questionBankViewModel = QuestionBankViewModel()
    @StateObject private var analyticsViewModel = AnalyticsViewModel()
    @StateObject private var premiumViewModel: PremiumViewModel
    @State private var selectedTab = 0
    @State private var showOnboarding = false
    @State private var currentTheme: NotasyonTheme = NotasyonTheme.current
    
    init() {
        let userVM = UserViewModel()
        self._userViewModel = StateObject(wrappedValue: userVM)
        self._studyPlanViewModel = StateObject(wrappedValue: StudyPlanViewModel())
        self._questionBankViewModel = StateObject(wrappedValue: QuestionBankViewModel())
        self._analyticsViewModel = StateObject(wrappedValue: AnalyticsViewModel())
        self._premiumViewModel = StateObject(wrappedValue: PremiumViewModel(userViewModel: userVM))
    }
    
    var body: some View {
        Group {
            if userViewModel.isLoading {
                LoadingView()
            } else if userViewModel.currentUser == nil {
                OnboardingView(userViewModel: userViewModel)
            } else {
                tabView
            }
        }
        .preferredColorScheme(currentTheme.colorScheme)
        .accentColor(NotasyonColors.primary)
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ThemeChanged"))) { _ in
            currentTheme = NotasyonTheme.current
        }
        .onAppear {
            // Set userViewModel reference immediately on appear
            studyPlanViewModel.userViewModel = userViewModel
            print("🔧 DEBUG: userViewModel reference set on appear")
            
            userViewModel.loadCurrentUser()
        }
        .onChange(of: userViewModel.currentUser, initial: true) { _, newUser in
            // Always set the userViewModel reference first, regardless of user state
            studyPlanViewModel.userViewModel = userViewModel
            print("🔧 DEBUG: userViewModel reference set in StudyPlanViewModel")
            
            if let user = newUser {
                print("✅ DEBUG: User found: \(user.name), setting up ViewModels...")
                
                studyPlanViewModel.loadStudyPlan(for: user)
                questionBankViewModel.loadQuestions(for: user)
                analyticsViewModel.loadAnalytics(for: user)
                
                // Check trial status
                premiumViewModel.checkTrialStatus()
            } else {
                print("⚠️ DEBUG: No user found yet")
            }
        }
        .fullScreenCover(isPresented: $premiumViewModel.showPaywall) {
            PaywallView(
                userViewModel: userViewModel,
                discount: premiumViewModel.paywallManager.currentDiscount,
                isLastChance: premiumViewModel.paywallManager.isLastChance
            )
            .onDisappear {
                premiumViewModel.dismissPaywall()
            }
        }
    }
    
    private var tabView: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                userViewModel: userViewModel,
                studyPlanViewModel: studyPlanViewModel,
                analyticsViewModel: analyticsViewModel,
                premiumViewModel: premiumViewModel,
                selectedTab: $selectedTab
            )
            .tabItem {
                Label("Ana Sayfa", systemImage: "house")
            }
            .tag(0)
            
            StudyPlannerView(
                userViewModel: userViewModel,
                viewModel: studyPlanViewModel
            )
            .tabItem {
                Label("Planlama", systemImage: "calendar")
            }
            .tag(1)
            
            QuestionBankView(
                userViewModel: userViewModel,
                viewModel: questionBankViewModel
            )
            .tabItem {
                Label("Soru Bankası", systemImage: "questionmark.circle")
            }
            .tag(2)
            
            AnalyticsView(
                userViewModel: userViewModel,
                viewModel: analyticsViewModel
            )
            .tabItem {
                Label("Analiz", systemImage: "chart.bar")
            }
            .tag(3)
            
            ProfileView(
                userViewModel: userViewModel
            )
            .tabItem {
                Label("Profil", systemImage: "person")
            }
            .tag(4)
        }
        .onChange(of: selectedTab, initial: false) { _, _ in
            // Generate haptic feedback on tab change
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
}

struct LoadingView: View {
    @State private var animationAmount = 1.0
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "graduationcap.fill")
                .font(.system(size: 70))
                .foregroundColor(NotasyonColors.primary)
                .scaleEffect(animationAmount)
                .opacity(2 - animationAmount)
                .animation(
                    .easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: true),
                    value: animationAmount
                )
            
            Text("NotasyoN")
                .font(.notasyonTitle)
                .foregroundColor(NotasyonColors.primary)
            
            Text("Hazırlanıyor...")
                .font(.notasyonBody)
                .foregroundColor(NotasyonColors.secondaryText)
        }
        .onAppear {
            animationAmount = 1.5
        }
    }
}

#Preview {
    MainTabView()
}
