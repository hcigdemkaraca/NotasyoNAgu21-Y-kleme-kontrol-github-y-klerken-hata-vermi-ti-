import SwiftUI
import UserNotifications

struct DayProgress: Identifiable {
    let id = UUID()
    let dayName: String
    let height: Double
    let isToday: Bool
    let hasStudied: Bool
}

struct HomeView: View {
    @ObservedObject var userViewModel: UserViewModel
    @ObservedObject var studyPlanViewModel: StudyPlanViewModel
    @ObservedObject var analyticsViewModel: AnalyticsViewModel
    @ObservedObject var premiumViewModel: PremiumViewModel
    @Binding var selectedTab: Int
    
    @State private var showMotivationalQuote = true
    @State private var isAICoachExpanded = false
    @State private var aiCoachInput = ""
    @State private var selectedQuote = ""
    @State private var weeklyProgressData: [DayProgress] = []
    @State private var showingNotificationSettings = false
    
    private let quotes = [
        "Her soru, bir adım daha yaklaştırır hedefine.",
        "Disiplin, yetenekten daha önemlidir.",
        "Başarısızlık, başarının öğretmenidir.",
        "Zaman en değerli sermayendir, boşa harcama.",
        "Çalışmak, şansı yakalamanın en iyi yoludur.",
        "Kendine inan, başaracaksın.",
        "Her gün, yeni bir başlangıçtır.",
        "Azim, imkansızı mümkün kılar.",
        "Hedefin büyük olsun, hayallerin sınırsız.",
        "Bugünün çabası, yarının başarısıdır.",
        "Öğrenmek, hayat boyu süren bir yolculuktur.",
        "Her zorluk, bir fırsattır.",
        "Başarı, hazırlık ve fırsatın buluşmasıdır.",
        "Kendini geliştir, sınırlarını zorla.",
        "Çalışmak, en iyi yatırımdır.",
        "Hedefine odaklan, engelleri aş.",
        "Her gün, bir önceki günden daha iyi ol.",
        "Başarı, tesadüf değil, seçimdir.",
        "Plan yap, hedef belirle, harekete geç.",
        "Öğrenme tutkusu, başarının anahtarıdır.",
        "Her soru çözümü, bir adım ileridir.",
        "Kendini motive et, başarıyı yakala.",
        "Zorluklar, karakterini güçlendirir.",
        "Başarı, sürekli çabanın sonucudur.",
        "Her gün, yeni bir fırsattır.",
        "Çalışmak, başarının tek yoludur.",
        "Kendine güven, hedefine odaklan.",
        "Azimle çalış, başarıyla sonuçlan.",
        "Hedefin büyük, çaban büyük olsun.",
        "Bugünün emeği, yarının meyvesidir."
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with greeting and countdown
                    headerSection
                    
                    // Trial banner
                    TrialBannerView(premiumViewModel: premiumViewModel)
                    
                    // Motivational quote card
                    if showMotivationalQuote {
                        motivationalQuoteCard
                    }
                    
                    // Daily study plan
                    if let todayGoal = studyPlanViewModel.todayGoal {
                        dailyPlanCard(todayGoal)
                    }
                    
                    // Quick stats
                    quickStatsCard
                    
                    // AI Coach section
                    aiCoachCard
                    
                    // Weekly progress preview
                    weeklyProgressCard
                }
                .padding(.horizontal)
            }
            .navigationTitle("NotasyoN")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingNotificationSettings = true
                    }) {
                        Image(systemName: "bell")
                            .foregroundColor(NotasyonColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showingNotificationSettings) {
                NotificationSettingsView()
            }
        }
        .onAppear {
            // Set quote only once when view appears
            if selectedQuote.isEmpty {
                selectedQuote = quotes.randomElement() ?? quotes[0]
            }
            
            // Initialize weekly progress data only once
            if weeklyProgressData.isEmpty {
                setupWeeklyProgressData()
            }
            
            // Record user activity for paywall funnel
            premiumViewModel.paywallManager.recordUserActivity()
        }
        .onReceive(userViewModel.$currentUser) { _ in
            // Update weekly progress data when user data changes
            setupWeeklyProgressData()
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Merhaba, \(userViewModel.currentUser?.name.components(separatedBy: " ").first ?? "Öğrenci")! 👋")
                    .font(.notasyonTitle2)
                    .foregroundColor(NotasyonColors.text)
                
                Text("\(userViewModel.currentUser?.examType.rawValue ?? "") ye \(analyticsViewModel.examCountdown) gün kaldı")
                    .font(.notasyonSubheadline)
                    .foregroundColor(analyticsViewModel.examCountdown < 30 ? NotasyonColors.error : NotasyonColors.secondaryText)
            }
            
            Spacer()
            
            // Study start button or Premium upgrade button
            if premiumViewModel.isPremium || premiumViewModel.isTrialActive {
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    selectedTab = 1
                }) {
                    Text("Çalışmaya Başla")
                        .font(.notasyonCallout.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(NotasyonColors.primary)
                        .cornerRadius(8)
                }
            } else {
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    premiumViewModel.showUpgradePrompt()
                }) {
                    Text("Premium'a Geç")
                        .font(.notasyonCallout.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(NotasyonColors.primary)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    private var motivationalQuoteCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Günün Motivasyonu")
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.primary)
                
                Spacer()
                
                // Refresh quote button
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedQuote = quotes.randomElement() ?? quotes[0]
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(NotasyonColors.primary)
                        .font(.system(size: 16))
                }
                
                Button(action: {
                    withAnimation {
                        showMotivationalQuote = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(NotasyonColors.secondaryText)
                }
            }
            
            Text(selectedQuote.isEmpty ? quotes[0] : selectedQuote)
                .font(.notasyonBody.italic())
                .foregroundColor(NotasyonColors.text)
                .padding(.vertical, 5)
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
        .transition(.opacity)
    }
    
    private func dailyPlanCard(_ goal: DailyGoal) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Bugünün Planı")
                    .font(.notasyonTitle3)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                Text(goal.isCompleted ? "Tamamlandı" : "\(goal.sessions.filter { $0.isCompleted }.count)/\(goal.sessions.count)")
                    .font(.notasyonCallout)
                    .foregroundColor(goal.isCompleted ? NotasyonColors.success : NotasyonColors.secondaryText)
            }
            
            // Progress bar
            let progress = Double(goal.sessions.filter { $0.isCompleted }.count) / Double(max(1, goal.sessions.count))
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.primary))
                .padding(.vertical, 4)
            
            // Session list
            ForEach(goal.sessions.prefix(3)) { session in
                if !session.isBreak {
                    HStack(spacing: 12) {
                        Image(systemName: session.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(session.isCompleted ? NotasyonColors.success : NotasyonColors.secondaryText)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.topic?.name ?? "Konu")
                                .font(.notasyonSubheadline.weight(.semibold))
                                .foregroundColor(session.isCompleted ? NotasyonColors.secondaryText : NotasyonColors.text)
                                .strikethrough(session.isCompleted)
                            
                            Text(session.subject?.name ?? "")
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.tertiaryText)
                        }
                        
                        Spacer()
                        
                        Text(formatDuration(session.duration))
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.tertiaryText)
                    }
                    .padding(.vertical, 6)
                }
            }
            
            if goal.sessions.count > 3 {
                Text("+ \(goal.sessions.count - 3) daha fazla")
                    .font(.notasyonCaption)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
            // Show all button
            NavigationLink(destination: StudyPlannerView(userViewModel: userViewModel, viewModel: studyPlanViewModel)) {
                Text("Tüm Planı Gör")
                    .font(.notasyonCallout.weight(.medium))
                    .foregroundColor(NotasyonColors.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(NotasyonColors.primary.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    private var quickStatsCard: some View {
        HStack(spacing: 12) {
            // Estimated score
            VStack(alignment: .leading, spacing: 4) {
                Text("Tahmini Puan")
                    .font(.notasyonCaption)
                    .foregroundColor(NotasyonColors.secondaryText)
                
                Text(String(format: "%.1f", analyticsViewModel.estimatedScore))
                    .font(.notasyonTitle3.bold())
                    .foregroundColor(NotasyonColors.text)
                
                let goalProgress = analyticsViewModel.estimatedScore / (userViewModel.currentUser?.targetScore ?? 1)
                
                ProgressView(value: min(1.0, goalProgress))
                    .progressViewStyle(LinearProgressViewStyle(tint: 
                                                                goalProgress < 0.5 ? NotasyonColors.error :
                                                               goalProgress < 0.8 ? NotasyonColors.warning :
                                                               NotasyonColors.success))
                    .padding(.top, 2)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(NotasyonColors.secondaryBackground)
            .cornerRadius(16)
            
            // Study streak
            VStack(alignment: .leading, spacing: 4) {
                Text("Çalışma Serisi")
                    .font(.notasyonCaption)
                    .foregroundColor(NotasyonColors.secondaryText)
                
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("7")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("gün")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.tertiaryText)
                }
                
                HStack(spacing: 2) {
                    ForEach(0..<7, id: \.self) { index in
                        Circle()
                            .fill(index < 7 ? NotasyonColors.success : NotasyonColors.tertiaryText.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 4)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(NotasyonColors.secondaryBackground)
            .cornerRadius(16)
        }
    }
    
    private var aiCoachCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header Button - Simple and reliable
            Button {
                print("🎯 AI Coach BUTTON tapped!") // Debug log
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    isAICoachExpanded.toggle()
                }
                // Record user activity
                premiumViewModel.paywallManager.recordUserActivity()
            } label: {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(NotasyonColors.primary)
                        .font(.title2)
                    
                    Text("AI Koç")
                        .font(.notasyonHeadline)
                        .foregroundColor(NotasyonColors.text)
                    
                    Spacer()
                    
                    // Yakında gelecek badge always visible
                    Text("Yakında!")
                        .font(.notasyonCaption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(NotasyonColors.primary)
                        .cornerRadius(8)
                    
                    Image(systemName: isAICoachExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(NotasyonColors.secondaryText)
                        .font(.notasyonBody)
                        .rotationEffect(.degrees(isAICoachExpanded ? 180 : 0))
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isAICoachExpanded)
                }
                .padding(.vertical, 4) // Daha geniş tıklama alanı
            }
            .buttonStyle(PlainButtonStyle()) // Default button styling'i kaldır
            
            if isAICoachExpanded {
                VStack(spacing: 16) {
                    // Coming Soon Badge
                    HStack {
                        Spacer()
                        Text("Yakında Geliyor")
                            .font(.notasyonCaption.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(NotasyonColors.primary)
                            .cornerRadius(12)
                        Spacer()
                    }
                    
                    // Coming Soon Message with excitement
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [NotasyonColors.primary.opacity(0.2), NotasyonColors.primary.opacity(0.1)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 35))
                                .foregroundColor(NotasyonColors.primary)
                        }
                        .scaleEffect(isAICoachExpanded ? 1.05 : 1.0)
                        .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: UUID())
                        
                        VStack(spacing: 8) {
                            Text("🤖 AI Koçun Çok Yakında!")
                                .font(.notasyonTitle3.weight(.bold))
                                .foregroundColor(NotasyonColors.text)
                                .multilineTextAlignment(.center)
                            
                            Text("Hayalini kurduğun kişisel YKS koçu geliyor! 🎯")
                                .font(.notasyonSubheadline.weight(.medium))
                                .foregroundColor(NotasyonColors.primary)
                                .multilineTextAlignment(.center)
                        }
                        
                        Text("✨ Sana özel çalışma planları\n📈 Zayıf konularında rehberlik\n💪 7/24 motivasyon desteği\n🎯 Akıllı soru önerileri")
                            .font(.notasyonBody)
                            .foregroundColor(NotasyonColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .padding(.vertical, 24)
                    
                    // Excitement indicator
                    HStack {
                        Spacer()
                        Text("Çok yakında yanında! 🔥")
                            .font(.notasyonCaption.weight(.semibold))
                            .foregroundColor(NotasyonColors.primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(NotasyonColors.primary.opacity(0.1))
                            .cornerRadius(20)
                        Spacer()
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    private var weeklyProgressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Haftalık İlerleyiş")
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                NavigationLink(destination: AnalyticsView(userViewModel: userViewModel, viewModel: analyticsViewModel)) {
                    Text("Tümü")
                        .font(.notasyonCallout)
                        .foregroundColor(NotasyonColors.primary)
                }
            }
            
            // Simple bar chart for weekly study time
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(weeklyProgressData) { dayData in
                    VStack {
                        Spacer()
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(dayData.isToday ? 
                                  NotasyonColors.primary :           // Bugün: mavi (çalışma takvimi ile aynı)
                                  dayData.hasStudied ? 
                                  NotasyonColors.success :           // Çalıştım: yeşil (çalışma takvimi ile aynı)  
                                  NotasyonColors.tertiaryText.opacity(0.3)) // Çalışmadım: gri (çalışma takvimi ile aynı)
                            .frame(height: 100 * dayData.height)
                            .animation(.none, value: dayData.height) // Remove animation
                        
                        Text(dayData.dayName)
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.tertiaryText)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 8)
            
            // Subject completion status
            if let weeklyGoal = studyPlanViewModel.studyPlan?.weeklyGoals.first,
               !weeklyGoal.focusSubjects.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Haftalık Odak Konuları")
                        .font(.notasyonSubheadline)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    ForEach(weeklyGoal.focusSubjects.prefix(2)) { subject in
                        if let targetCompletion = weeklyGoal.completionTargets[subject.id.uuidString],
                           let currentCompletion = studyPlanViewModel.weeklyCompletion[subject.id.uuidString] {
                            HStack {
                                Text(subject.name)
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.text)
                                
                                Spacer()
                                
                                Text("\(Int(currentCompletion * 100))% / \(Int(targetCompletion * 100))%")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.secondaryText)
                            }
                            
                            ProgressView(value: currentCompletion, total: targetCompletion)
                                .progressViewStyle(LinearProgressViewStyle(tint: Color(subject.color)))
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // Helper function to format time duration
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours) sa \(minutes) dk"
        } else {
            return "\(minutes) dk"
        }
    }
    
    // Setup weekly progress data with real study session data
    private func setupWeeklyProgressData() {
        let dayNames = ["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"]
        let calendar = Calendar.current
        let today = Date()
        let currentWeekday = calendar.component(.weekday, from: today) - 1 // 0-based index (Sunday = 0)
        
        // Get start of current week (Monday)
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday == 1) ? 6 : (weekday - 2) // Adjust for Monday start
        let startOfWeek = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today
        
        weeklyProgressData = (0..<7).map { day in
            // Get the date for this day of the week
            let dayDate = calendar.date(byAdding: .day, value: day, to: startOfWeek) ?? today
            
            // Check if user studied on this day using real study sessions
            let hasStudied = userViewModel.currentUser?.studySessions.contains { session in
                calendar.isDate(session.date, inSameDayAs: dayDate)
            } ?? false
            
            // Calculate study time for height (in hours)
            let studyTimeOnDay = userViewModel.currentUser?.studySessions
                .filter { calendar.isDate($0.date, inSameDayAs: dayDate) }
                .reduce(0) { $0 + $1.duration } ?? 0
            
            let studyHours = studyTimeOnDay / 3600 // Convert to hours
            let height = min(max(studyHours / 3.0, 0.1), 1.0) // Scale to 0.1-1.0, max 3 hours
            
            // Check if this is today (using adjusted weekday calculation)
            let isToday = calendar.isDate(dayDate, inSameDayAs: today)
            
            return DayProgress(
                dayName: dayNames[day],
                height: height,
                isToday: isToday,
                hasStudied: hasStudied
            )
        }
    }
}

// MARK: - Notification Settings View
struct NotificationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var studyReminders = UserDefaults.standard.bool(forKey: "study_reminders")
    @State private var achievementAlerts = UserDefaults.standard.bool(forKey: "achievement_alerts")
    @State private var weeklyReports = UserDefaults.standard.bool(forKey: "weekly_reports")
    @State private var dailyGoalReminders = UserDefaults.standard.bool(forKey: "daily_goal_reminders")
    @State private var studyReminderTime = Date()
    @State private var showingPermissionAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Çalışma Hatırlatmaları") {
                    Toggle("Günlük Çalışma Hatırlatması", isOn: $studyReminders)
                        .onChange(of: studyReminders, initial: false) { _, newValue in
                            if newValue {
                                requestNotificationPermission()
                            }
                            saveSettings()
                        }
                    
                    if studyReminders {
                        DatePicker("Hatırlatma Saati", 
                                 selection: $studyReminderTime, 
                                 displayedComponents: .hourAndMinute)
                            .onChange(of: studyReminderTime, initial: false) { _, _ in
                                scheduleStudyReminder()
                                saveSettings()
                            }
                    }
                    
                    Toggle("Günlük Hedef Hatırlatması", isOn: $dailyGoalReminders)
                        .onChange(of: dailyGoalReminders, initial: false) { _, _ in
                            saveSettings()
                        }
                }
                
                Section("İstatistik ve Başarı Bildirimleri") {
                    Toggle("Başarı Bildirimleri", isOn: $achievementAlerts)
                        .onChange(of: achievementAlerts, initial: false) { _, _ in
                            saveSettings()
                        }
                    
                    Toggle("Haftalık Raporlar", isOn: $weeklyReports)
                        .onChange(of: weeklyReports, initial: false) { _, _ in
                            saveSettings()
                        }
                }
                
                Section {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(NotasyonColors.primary)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Bildirimler Hakkında")
                                .font(.notasyonSubheadline.bold())
                            Text("Çalışma motivasyonunuzu artırmak ve hedeflerinizi takip etmenize yardımcı olmak için size uygun zamanlarda bildirimler göndeririz.")
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.secondaryText)
                        }
                    }
                } header: {
                    Text("")
                }
            }
            .navigationTitle("Bildirim Ayarları")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                    .foregroundColor(NotasyonColors.primary)
                }
            }
            .onAppear {
                loadSettings()
            }
            .alert("Bildirim İzni Gerekli", isPresented: $showingPermissionAlert) {
                Button("İptal", role: .cancel) {
                    studyReminders = false
                    saveSettings()
                }
                Button("Ayarlara Git") {
                    openSettings()
                }
            } message: {
                Text("Çalışma hatırlatmaları için bildirim izni gerekiyor. Lütfen Ayarlar'dan bildirimleri etkinleştirin.")
            }
        }
    }
    
    private func loadSettings() {
        // Load existing settings or set defaults
        if UserDefaults.standard.object(forKey: "study_reminders") == nil {
            UserDefaults.standard.set(true, forKey: "study_reminders")
            UserDefaults.standard.set(true, forKey: "achievement_alerts") 
            UserDefaults.standard.set(false, forKey: "weekly_reports")
            UserDefaults.standard.set(true, forKey: "daily_goal_reminders")
        }
        
        studyReminders = UserDefaults.standard.bool(forKey: "study_reminders")
        achievementAlerts = UserDefaults.standard.bool(forKey: "achievement_alerts")
        weeklyReports = UserDefaults.standard.bool(forKey: "weekly_reports")
        dailyGoalReminders = UserDefaults.standard.bool(forKey: "daily_goal_reminders")
        
        // Set default reminder time to 9:00 AM if not set
        if let savedTime = UserDefaults.standard.object(forKey: "study_reminder_time") as? Date {
            studyReminderTime = savedTime
        } else {
            let calendar = Calendar.current
            studyReminderTime = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
        }
    }
    
    private func saveSettings() {
        UserDefaults.standard.set(studyReminders, forKey: "study_reminders")
        UserDefaults.standard.set(achievementAlerts, forKey: "achievement_alerts")
        UserDefaults.standard.set(weeklyReports, forKey: "weekly_reports")
        UserDefaults.standard.set(dailyGoalReminders, forKey: "daily_goal_reminders")
        UserDefaults.standard.set(studyReminderTime, forKey: "study_reminder_time")
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    scheduleStudyReminder()
                } else {
                    showingPermissionAlert = true
                }
            }
        }
    }
    
    private func scheduleStudyReminder() {
        let center = UNUserNotificationCenter.current()
        
        // Remove existing study reminder
        center.removePendingNotificationRequests(withIdentifiers: ["daily_study_reminder"])
        
        guard studyReminders else { return }
        
        // Create new reminder
        let content = UNMutableNotificationContent()
        content.title = "Çalışma Zamanı! 📚"
        content.body = "Günlük hedefinizi gerçekleştirmek için çalışmaya başlayabilirsiniz."
        content.sound = .default
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: studyReminderTime)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_study_reminder", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    private func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
}

#Preview {
    let userVM = UserViewModel()
    return HomeView(
        userViewModel: userVM,
        studyPlanViewModel: StudyPlanViewModel(),
        analyticsViewModel: AnalyticsViewModel(),
        premiumViewModel: PremiumViewModel(userViewModel: userVM),
        selectedTab: .constant(0)
    )
}
