import SwiftUI
import UserNotifications
import PhotosUI
import Photos
import PDFKit

#if canImport(UIKit)
import UIKit
#endif

struct ProfileView: View {
    @ObservedObject var userViewModel: UserViewModel
    @State private var showingSettings = false
    @State private var showingAchievements = false
    @State private var showingEditProfile = false
    @State private var showingResetConfirmation = false
    @State private var showingLogoutAlert = false
    @State private var resetWarningLevel: Int = 0
    @State private var showingResetWarning = false
    @State private var showingFireworks = false
    @State private var fireworksMessage = ""
    
    var body: some View {
        NavigationView {
            mainContent
        }
        .onAppear {
            checkForNewAchievements()
        }
    }
    
    private var mainContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                profileHeader
                statsCards
                recentAchievementsCard
                studyStreakCard
                settingsSection
            }
            .padding(.horizontal)
        }
        .navigationTitle("Profil")
        .toolbar {
            leadingToolbarButton
            trailingToolbarButton
        }
        .modifier(SheetsModifier(
            showingSettings: $showingSettings,
            showingAchievements: $showingAchievements,
            showingEditProfile: $showingEditProfile,
            userViewModel: userViewModel
        ))
        .modifier(AlertsModifier(
            showingResetWarning: $showingResetWarning,
            showingLogoutAlert: $showingLogoutAlert,
            resetWarningLevel: $resetWarningLevel,
            getResetWarningTitle: getResetWarningTitle,
            getResetButtonTitle: getResetButtonTitle,
            getResetWarningMessage: getResetWarningMessage,
            userViewModel: userViewModel
        ))
        .overlay {
            if showingFireworks {
                FireworksView(message: fireworksMessage, isPresented: $showingFireworks)
            }
        }
    }
    
    private var leadingToolbarButton: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button(action: {
                resetWarningLevel += 1
                showingResetWarning = true
            }) {
                Image(systemName: "arrow.counterclockwise")
                    .foregroundColor(NotasyonColors.warning)
            }
        }
    }
    
    private var trailingToolbarButton: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button(action: {
                showingSettings = true
            }) {
                Image(systemName: "gearshape")
                    .foregroundColor(NotasyonColors.primary)
            }
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar and name
            VStack(spacing: 12) {
                Button(action: {
                    showingEditProfile = true
                }) {
                    ZStack {
                        Circle()
                            .fill(NotasyonColors.primary.gradient)
                            .frame(width: 100, height: 100)
                        if let path = userViewModel.currentUser?.avatarImagePath,
                           let uiImage = UIImage(contentsOfFile: path) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: userViewModel.currentUser?.avatar ?? "person.crop.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.white)
                        }
                    }
                    .overlay(
                        Circle()
                            .stroke(NotasyonColors.background, lineWidth: 4)
                    )
                    .shadow(color: NotasyonColors.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                
                VStack(spacing: 4) {
                    Text(userViewModel.currentUser?.name ?? "Öğrenci")
                        .font(.notasyonTitle2)
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("\(userViewModel.currentUser?.examType.rawValue ?? "") Öğrencisi")
                        .font(.notasyonSubheadline)
                        .foregroundColor(NotasyonColors.secondaryText)
                }
            }
            
            // Exam countdown and target
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("Hedef Puan")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    Text("\(Int(userViewModel.currentUser?.targetScore ?? 0))")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.primary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.primary.opacity(0.1))
                .cornerRadius(12)
                
                VStack(spacing: 4) {
                    Text("Kalan Gün")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    let remainingDays = Calendar.current.dateComponents([.day], from: Date(), to: userViewModel.currentUser?.examDate ?? Date()).day ?? 0
                    
                    Text("\(remainingDays)")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(remainingDays < 30 ? NotasyonColors.error : NotasyonColors.primary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.secondary.opacity(0.1))
                .cornerRadius(12)
                
                VStack(spacing: 4) {
                    Text("Üyelik")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    let daysSinceJoin = Calendar.current.dateComponents([.day], from: userViewModel.currentUser?.joinDate ?? Date(), to: Date()).day ?? 0
                    
                    Text("\(daysSinceJoin) gün")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.success)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.success.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Stats Cards
    private var statsCards: some View {
        VStack(spacing: 12) {
            Text("Bu Hafta")
                .font(.notasyonHeadline)
                .foregroundColor(NotasyonColors.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                // Study time
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(NotasyonColors.primary)
                        Text("Çalışma Süresi")
                            .font(.notasyonSubheadline)
                            .foregroundColor(NotasyonColors.text)
                    }
                    
                    Text(userViewModel.formatStudyTime(userViewModel.currentUser?.thisWeekStudyTime ?? 0))
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("Hedef: \(userViewModel.formatStudyTime(userViewModel.currentUser?.weeklyStudyGoal ?? 75600))")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    let weeklyProgress = (userViewModel.currentUser?.thisWeekStudyTime ?? 0) / (userViewModel.currentUser?.weeklyStudyGoal ?? 75600)
                    ProgressView(value: weeklyProgress, total: 1.0)
                        .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.primary))
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.secondaryBackground)
                .cornerRadius(12)
                
                // Questions solved
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(NotasyonColors.secondary)
                        Text("Çözülen Soru")
                            .font(.notasyonSubheadline)
                            .foregroundColor(NotasyonColors.text)
                    }
                    
                    Text("\(userViewModel.currentUser?.thisWeekQuestionCount ?? 0)")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("Hedef: \(userViewModel.currentUser?.weeklyQuestionGoal ?? 350)")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    let questionProgress = Double(userViewModel.currentUser?.thisWeekQuestionCount ?? 0) / Double(userViewModel.currentUser?.weeklyQuestionGoal ?? 350)
                    ProgressView(value: questionProgress, total: 1.0)
                        .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.secondary))
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.secondaryBackground)
                .cornerRadius(12)
            }
            
            HStack(spacing: 12) {
                // Accuracy rate
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "target")
                            .foregroundColor(NotasyonColors.success)
                        Text("Doğruluk Oranı")
                            .font(.notasyonSubheadline)
                            .foregroundColor(NotasyonColors.text)
                    }
                    
                    Text("%\(Int(userViewModel.currentUser?.thisWeekAccuracy ?? 0))")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    let accuracyChange = userViewModel.getAccuracyChangeText()
                    let accuracyColor = userViewModel.getAccuracyChangeColor()
                    
                    HStack(spacing: 4) {
                        let change = (userViewModel.currentUser?.thisWeekAccuracy ?? 0) - (userViewModel.currentUser?.lastWeekAccuracy ?? 0)
                        if change > 0 {
                            Image(systemName: "arrow.up")
                                .font(.notasyonCaption)
                                .foregroundColor(accuracyColor)
                        } else if change < 0 {
                            Image(systemName: "arrow.down")
                                .font(.notasyonCaption)
                                .foregroundColor(accuracyColor)
                        } else {
                            Image(systemName: "minus")
                                .font(.notasyonCaption)
                                .foregroundColor(accuracyColor)
                        }
                        Text(accuracyChange)
                            .font(.notasyonCaption)
                            .foregroundColor(accuracyColor)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.secondaryBackground)
                .cornerRadius(12)
                
                // Streak
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "flame")
                            .foregroundColor(NotasyonColors.warning)
                        Text("Çalışma Serisi")
                            .font(.notasyonSubheadline)
                            .foregroundColor(NotasyonColors.text)
                    }
                    
                    Text("\(userViewModel.currentUser?.currentStudyStreak ?? 0) gün")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("En uzun: \(userViewModel.currentUser?.longestStudyStreak ?? 0) gün")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.secondaryBackground)
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Recent Achievements Card
    private var recentAchievementsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Son Başarılar")
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                Button(action: {
                    showingAchievements = true
                }) {
                    Text("Tümü")
                        .font(.notasyonCallout)
                        .foregroundColor(NotasyonColors.primary)
                }
            }
            
            if let achievements = userViewModel.currentUser?.achievements, !achievements.isEmpty {
                LazyVStack(spacing: 12) {
                    ForEach(achievements.prefix(3)) { achievement in
                        achievementRow(achievement)
                    }
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "star.circle")
                        .font(.system(size: 40))
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    Text("Henüz başarı yok")
                        .font(.notasyonBody)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    Text("Çalışmaya devam et ve ilk başarını kazan!")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.tertiaryText)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    private func achievementRow(_ achievement: Achievement) -> some View {
        HStack(spacing: 12) {
            Image(systemName: achievement.iconName)
                .font(.notasyonTitle3)
                .foregroundColor(achievementColor(for: achievement.type))
                .frame(width: 40, height: 40)
                .background(achievementColor(for: achievement.type).opacity(0.1))
                .cornerRadius(20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.notasyonSubheadline.bold())
                    .foregroundColor(NotasyonColors.text)
                
                Text(achievement.description)
                    .font(.notasyonCaption)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Text(formatAchievementDate(achievement.dateEarned))
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.tertiaryText)
        }
        .padding()
        .background(NotasyonColors.background)
        .cornerRadius(12)
    }
    
    // MARK: - Study Streak Card
    private var studyStreakCard: some View {
        VStack(alignment: .leading, spacing: 16) {
                                Text("Çalışma Takvimi")
                .font(.notasyonHeadline)
                .foregroundColor(NotasyonColors.text)
            
            // Calendar grid for the current month
            let calendar = Calendar.current
            let today = Date()
            let startOfMonth = calendar.dateInterval(of: .month, for: today)?.start ?? today
            let daysInMonth = calendar.range(of: .day, in: .month, for: today)?.count ?? 30
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                // Weekday headers
                ForEach(Array(["P", "S", "Ç", "P", "C", "C", "P"].enumerated()), id: \.offset) { _, day in
                    Text(day)
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                        .frame(width: 32, height: 32)
                }
                
                // Days of the month
                ForEach(1...daysInMonth, id: \.self) { day in
                                            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                        // Check if user actually studied on this date
                        let hasStudied = userViewModel.currentUser?.studySessions.contains { session in
                            calendar.isDate(session.date, inSameDayAs: date)
                        } ?? false
                        let isToday = calendar.isDate(date, inSameDayAs: today)
                        let isFuture = date > today
                        
                        Text("\(day)")
                            .font(.notasyonCaption)
                            .foregroundColor(
                                isFuture ? NotasyonColors.tertiaryText :
                                isToday ? .white :
                                hasStudied ? .white : NotasyonColors.text
                            )
                            .frame(width: 32, height: 32)
                            .background(
                                Circle().fill(
                                    isFuture ? Color.clear :
                                    isToday ? NotasyonColors.primary :
                                    hasStudied ? NotasyonColors.success : NotasyonColors.tertiaryText.opacity(0.1)
                                )
                            )
                    }
                }
            }
            
            // Legend
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(NotasyonColors.success)
                        .frame(width: 12, height: 12)
                    Text("Çalıştım")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                }
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(NotasyonColors.primary)
                        .frame(width: 12, height: 12)
                    Text("Bugün")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                }
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(NotasyonColors.tertiaryText.opacity(0.3))
                        .frame(width: 12, height: 12)
                    Text("Çalışmadım")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                }
                
                Spacer()
            }
            .padding(.top, 8)
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(spacing: 12) {
            // Edit profile
            Button(action: {
                showingEditProfile = true
            }) {
                settingsRow(
                    icon: "person.circle",
                    title: "Profili Düzenle",
                    subtitle: "İsim, hedef puan ve sınav tarihi",
                    color: NotasyonColors.primary
                )
            }
            
            // Notifications
            Button(action: {
                showingSettings = true
            }) {
                settingsRow(
                    icon: "bell",
                    title: "Bildirimler",
                    subtitle: "Çalışma hatırlatmaları ve başarılar",
                    color: NotasyonColors.secondary
                )
            }
            
            // Data and privacy
            Button(action: {
                // Navigate to privacy settings
            }) {
                settingsRow(
                    icon: "lock.shield",
                    title: "Gizlilik",
                    subtitle: "Veri kullanımı ve gizlilik ayarları",
                    color: NotasyonColors.info
                )
            }
            
            // Help and support
            Button(action: {
                openInstagramSupport()
            }) {
                settingsRow(
                    icon: "questionmark.circle",
                    title: "Yardım ve Destek",
                    subtitle: "SSS, iletişim ve geri bildirim",
                    color: NotasyonColors.warning
                )
            }
            
            // Logout
            Button(action: {
                showingLogoutAlert = true
            }) {
                settingsRow(
                    icon: "rectangle.portrait.and.arrow.right",
                    title: "Çıkış Yap",
                    subtitle: "Hesabından güvenli şekilde çık",
                    color: NotasyonColors.error
                )
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    private func settingsRow(icon: String, title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.notasyonTitle3)
                .foregroundColor(color)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.notasyonSubheadline.bold())
                    .foregroundColor(NotasyonColors.text)
                
                Text(subtitle)
                    .font(.notasyonCaption)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.tertiaryText)
        }
        .padding()
        .background(NotasyonColors.background)
        .cornerRadius(12)
    }
    
    // MARK: - Helper Methods
    private func achievementColor(for type: Achievement.AchievementType) -> Color {
        switch type {
        case .streak:
            return NotasyonColors.warning
        case .milestone:
            return NotasyonColors.primary
        case .improvement:
            return NotasyonColors.success
        case .challenge:
            return NotasyonColors.secondary
        case .special:
            return NotasyonColors.accent
        }
    }
    
    private func formatAchievementDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "dd MMM"
        return formatter.string(from: date)
    }
    
    // MARK: - External Links
    private func openInstagramSupport() {
        // Önce uygulama şemasıyla dene; başarısız olursa evrensel linke düş
        let appURL = URL(string: "instagram://user?username=hcigdemkaraca")!
        let universalURL = URL(string: "https://instagram.com/_u/hcigdemkaraca")!
        let webURL = URL(string: "https://www.instagram.com/hcigdemkaraca")!
        if UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
        } else {
            // Universal link genelde uygulamayı açar; değilse Safari'de açılır
            UIApplication.shared.open(universalURL) { success in
                if !success {
                    UIApplication.shared.open(webURL)
                }
            }
        }
    }
    
    // MARK: - 3-Level Reset Warning System
    private func getResetWarningTitle() -> String {
        switch resetWarningLevel {
        case 1:
            return "⚠️ İstatistikleri Sıfırla"
        case 2:
            return "🚨 Son Uyarı!"
        case 3:
            return "❌ GERÇEKTEN EMİN MİSİN?"
        default:
            return "İstatistikleri Sıfırla"
        }
    }
    
    private func getResetButtonTitle() -> String {
        switch resetWarningLevel {
        case 1:
            return "Devam Et"
        case 2:
            return "Eminim, Devam Et"
        default:
            return "Devam Et"
        }
    }
    
    private func getResetWarningMessage() -> String {
        switch resetWarningLevel {
        case 1:
            return "Tüm çalışma istatistiklerin silinecek. Bu işlemi gerçekten yapmak istiyor musun? 🤔"
        case 2:
            return "⚠️ DİKKAT! Bu işlem GERİ ALINAMAZ!\n\nTüm çalışma geçmişin, test sonuçların ve ilerleme bilgilerin tamamen silinecek. Emin misin? 😰"
        case 3:
            return "🔥 SON ŞANS! 🔥\n\nBu butona basarsan tüm emeklerin yok olacak:\n• Çalışma sürelerin ⏱️\n• Soru çözüm sayıların 📊\n• Başarı serilerin 🔥\n• Konu ilerlemelin 📈\n• Test sonuçların 📝\n\nGERÇEKTEN EMİN MİSİN?"
        default:
            return "İstatistikleri sıfırlamak istiyor musun?"
        }
    }
    
    // MARK: - Achievement Fireworks System
    private func checkForNewAchievements() {
        guard let user = userViewModel.currentUser else { return }
        
        let streakCount = user.currentStudyStreak
        let lastCheckedStreak = UserDefaults.standard.integer(forKey: "lastCheckedStreakForFireworks")
        
        // Check if we need to show fireworks for achieving certain streaks
        if streakCount >= 1 && streakCount > lastCheckedStreak {
            var shouldShowFireworks = false
            var message = ""
            
            switch streakCount {
            case 1:
                shouldShowFireworks = lastCheckedStreak < 1
                message = "🎉 İlk Gün Tamamlandı! 🎉\n\nHarika başlangıç! Motivasyonunu kaybetme! 💪"
            case 2:
                shouldShowFireworks = lastCheckedStreak < 2
                message = "🔥 2 Gün Üst Üste! 🔥\n\nSüper! Momentum kazanıyorsun! 🚀"
            case 3:
                shouldShowFireworks = lastCheckedStreak < 3
                message = "⭐ 3 Gün Seri! ⭐\n\nİnanılmaz! Artık bir alışkanlık haline getiriyorsun! 🌟"
            default:
                break
            }
            
            if shouldShowFireworks {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    fireworksMessage = message
                    showingFireworks = true
                    UserDefaults.standard.set(streakCount, forKey: "lastCheckedStreakForFireworks")
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SettingsView: View {
    @ObservedObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var notificationsEnabled = true
    @State private var studyReminders = true
    @State private var achievementAlerts = true
    @State private var weeklyReports = false
    @State private var selectedTheme = NotasyonTheme.current
    @State private var reminderTime1 = Date()
    @State private var reminderTime2 = Date()
    @State private var reminderTime3 = Date()
    @State private var reminderEnabled1 = true
    @State private var reminderEnabled2 = false
    @State private var reminderEnabled3 = false
    @State private var showingFirstResetConfirm = false
    @State private var showingSecondResetConfirm = false
    @State private var resetScope: ResetScope = .daily
    @State private var showingAppResetFirst = false
    @State private var showingAppResetSecond = false
    @State private var showingComingSoonAlert = false
    @State private var comingSoonTitle = ""
    
    enum ResetScope: String, CaseIterable {
        case daily = "Günlük"
        case weekly = "Haftalık"
        case monthly = "Aylık"
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("🔔")
                                .font(.title2)
                            Text("Bildirimleri Etkinleştir")
                                .font(.headline)
                            Spacer()
                            Toggle("", isOn: $notificationsEnabled)
                                .onChange(of: notificationsEnabled) { newValue in
                                    if newValue {
                                        requestNotificationPermission()
                                    }
                                }
                        }
                        
                        if !notificationsEnabled {
                            Text("💡 Bildirimleri açarak çalışma motivasyonunu artır!")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.leading, 30)
                        }
                    }
                    
                    if notificationsEnabled {
                        VStack(spacing: 16) {
                            // Study Reminders
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("📚")
                                        .font(.title2)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Çalışma Hatırlatmaları")
                                            .font(.subheadline.weight(.medium))
                                        Text("Günlük çalışma hedeflerini kaçırmamak için hatırlatıcılar al! 💪")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Toggle("", isOn: $studyReminders)
                                        .onChange(of: studyReminders) { _ in
                                            saveNotificationSettings()
                                        }
                                }
                                
                                if studyReminders {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text("Hatırlatma Saatleri ⏰")
                                            .font(.notasyonCallout.weight(.semibold))
                                            .foregroundColor(NotasyonColors.text)
                                        
                                        // 1. Hatırlatma
                                        HStack {
                                            Toggle("", isOn: $reminderEnabled1)
                                                .labelsHidden()
                                            
                                            DatePicker("", selection: $reminderTime1, displayedComponents: .hourAndMinute)
                                                .labelsHidden()
                                                .onChange(of: reminderTime1) { _ in
                                                    saveNotificationSettings()
                                                }
                                            
                                            Text("1. Hatırlatma")
                                                .font(.notasyonCallout)
                                                .foregroundColor(NotasyonColors.tertiaryText)
                                            
                                            Spacer()
                                        }
                                        
                                        // 2. Hatırlatma
                                        HStack {
                                            Toggle("", isOn: $reminderEnabled2)
                                                .labelsHidden()
                                            
                                            DatePicker("", selection: $reminderTime2, displayedComponents: .hourAndMinute)
                                                .labelsHidden()
                                                .onChange(of: reminderTime2) { _ in
                                                    saveNotificationSettings()
                                                }
                                            
                                            Text("2. Hatırlatma")
                                                .font(.notasyonCallout)
                                                .foregroundColor(NotasyonColors.tertiaryText)
                                            
                                            Spacer()
                                        }
                                        
                                        // 3. Hatırlatma
                                        HStack {
                                            Toggle("", isOn: $reminderEnabled3)
                                                .labelsHidden()
                                            
                                            DatePicker("", selection: $reminderTime3, displayedComponents: .hourAndMinute)
                                                .labelsHidden()
                                                .onChange(of: reminderTime3) { _ in
                                                    saveNotificationSettings()
                                                }
                                            
                                            Text("3. Hatırlatma")
                                                .font(.notasyonCallout)
                                                .foregroundColor(NotasyonColors.tertiaryText)
                                            
                                            Spacer()
                                        }
                                        
                                        Text("💡 Her hatırlatmada günlük hedef tamamlanma yüzdeniz gösterilir!")
                                            .font(.notasyonCaption)
                                            .foregroundColor(NotasyonColors.tertiaryText)
                                            .padding(.top, 4)
                                    }
                                    .padding()
                                    .background(NotasyonColors.secondaryBackground.opacity(0.5))
                                    .cornerRadius(12)
                                }
                            }
                            
                            Divider()
                            
                            // Achievement Alerts  
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("🏆")
                                        .font(.title2)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Başarı Bildirimleri")
                                            .font(.subheadline.weight(.medium))
                                        Text("Hedeflere ulaştığında kutlama bildirimleri al! 🎉")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Toggle("", isOn: $achievementAlerts)
                                        .onChange(of: achievementAlerts) { _ in
                                            saveNotificationSettings()
                                        }
                                }
                                
                                if achievementAlerts {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("🎯 Bildirimlerde gösterilecek:")
                                            .font(.notasyonCaption.weight(.semibold))
                                            .foregroundColor(NotasyonColors.primary)
                                        
                                        Text("• Günlük hedef tamamlama 🎉")
                                        Text("• Yeni başarı rozetleri 🏅")
                                        Text("• Çalışma serisi rekorları 🔥")
                                        Text("• Konu ustalık seviyeleri ⭐")
                                        Text("• Test sonuçları 📊")
                                    }
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                    .padding(.leading, 20)
                                }
                            }
                            
                            Divider()
                            
                            // Weekly Reports
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("📊")
                                        .font(.title2)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Haftalık Raporlar")
                                            .font(.subheadline.weight(.medium))
                                        Text("Haftada bir ilerleme raporunu görüntüle! 📈")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Toggle("", isOn: $weeklyReports)
                                        .onChange(of: weeklyReports) { _ in
                                            saveNotificationSettings()
                                        }
                                }
                                
                                if weeklyReports {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("📈 Haftalık raporda gösterilecek:")
                                            .font(.notasyonCaption.weight(.semibold))
                                            .foregroundColor(NotasyonColors.primary)
                                        
                                        Text("• Toplam çalışma süresi ⏱️")
                                        Text("• Çözülen soru sayısı 📝")
                                        Text("• En iyi performans gösterilen konular 🎯")
                                        Text("• Haftalık hedef tamamlama oranı 📊")
                                        Text("• Bir sonraki hafta için öneriler 💡")
                                    }
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                    .padding(.leading, 20)
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                } header: {
                    Text("Bildirimler")
                } footer: {
                    if notificationsEnabled {
                        Text("🌟 Bu bildirimler seni motive edecek ve çalışma rutinini güçlendirecek!")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Görünüm") {
                    Picker("Tema", selection: $selectedTheme) {
                        ForEach(NotasyonTheme.allCases, id: \.self) { theme in
                            Text(themeDisplayName(theme)).tag(theme)
                        }
                    }
                    .onChange(of: selectedTheme) { newTheme in
                        NotasyonTheme.current = newTheme
                        // Notify other views to update theme instantly
                        NotificationCenter.default.post(name: NSNotification.Name("ThemeChanged"), object: nil)
                    }
                }
                
                Section("Veri") {
                    Button("Kullanıcı Verileri Dışa Aktar") {
                        exportUserDataAsPDF()
                    }
                    
                    Button("Önbelleği Temizle") {
                        // Clear cache
                    }
                    
                    Picker("Sıfırlama Kapsamı", selection: $resetScope) {
                        ForEach(ResetScope.allCases, id: \.self) { scope in
                            Text(scope.rawValue).tag(scope)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    Button("İstatistikleri Sıfırla", role: .destructive) {
                        showingFirstResetConfirm = true
                    }

                    Button("Uygulamayı Sıfırla", role: .destructive) {
                        showingAppResetFirst = true
                    }
                }
                
                Section("Yardım ve Destek") {
                    Button("Destek Talebi") {
                        // Open email support
                        openEmailSupport()
                    }
                    
                    Button("Sık Sorulan Sorular 🤔") {
                        comingSoonTitle = "Sık Sorulan Sorular"
                        showingComingSoonAlert = true
                    }
                    
                    Button("Kullanım Kılavuzu 📚") {
                        comingSoonTitle = "Kullanım Kılavuzu"
                        showingComingSoonAlert = true
                    }
                }
                
                Section("Arkadaşlarını Davet Et 🎁") {
                    Button("Arkadaşını davet et, %5 indirim kazan! 🎉") {
                        shareReferralCode()
                    }
                    .foregroundColor(NotasyonColors.primary)
                    
                    HStack {
                        Text("Referans Kodun")
                        Spacer()
                        Text(getReferralCode())
                            .foregroundColor(NotasyonColors.secondaryText)
                            .font(.monospaced(.callout)())
                    }
                    
                    HStack {
                        Text("Davet Ettiğin Arkadaşlar")
                        Spacer()
                        Text("\(getReferralCount())")
                            .foregroundColor(NotasyonColors.success)
                            .font(.notasyonCallout.weight(.semibold))
                    }
                }
                
                Section("Hakkında") {
                    HStack {
                        Text("Uygulama")
                        Spacer()
                        Text("NotasyoN")
                            .foregroundColor(NotasyonColors.secondaryText)
                    }
                    
                    HStack {
                        Text("Geliştirici")
                        Spacer()
                        Text("Hatice Çiğdem Karaca")
                            .foregroundColor(NotasyonColors.secondaryText)
                    }
                    
                    HStack {
                        Text("Versiyon")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(NotasyonColors.secondaryText)
                    }
                    
                    Button("Gizlilik Politikası") {
                        // Show privacy policy
                    }
                    
                    Button("Kullanım Şartları") {
                        // Show terms of service
                    }
                }
            }
            .navigationTitle("Ayarlar")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadNotificationSettings()
            }
            .alert("Sıfırlama Onayı", isPresented: $showingFirstResetConfirm) {
                Button("İptal", role: .cancel) {}
                Button("Eminim", role: .destructive) { showingSecondResetConfirm = true }
            } message: {
                Text("Seçili kapsamda (\(resetScope.rawValue)) istatistikleri sıfırlamak istiyor musunuz?")
            }
            .alert("Son Onay", isPresented: $showingSecondResetConfirm) {
                Button("Vazgeç", role: .cancel) {}
                Button("Evet, sıfırla", role: .destructive) { performStatsReset(scope: resetScope) }
            } message: {
                Text("Bu işlem geri alınamaz. Sıfırlama işlemini onaylıyor musunuz?")
            }

            .alert("Uygulamayı Sıfırla", isPresented: $showingAppResetFirst) {
                Button("İptal", role: .cancel) {}
                Button("Devam", role: .destructive) { showingAppResetSecond = true }
            } message: { Text("Tüm kullanıcı verileri ve ayarlar silinecek. Devam edilsin mi?") }
            .alert("Son Onay", isPresented: $showingAppResetSecond) {
                Button("Vazgeç", role: .cancel) {}
                Button("Evet, tümünü sil", role: .destructive) {
                    userViewModel.resetApp()
                    dismiss()
                }
            } message: { Text("Bu işlem geri alınamaz.") }
            .alert(comingSoonTitle, isPresented: $showingComingSoonAlert) {
                Button("Tamam") { }
            } message: {
                Text("Bu özellik şu anda hazırlanıyor! 🚀\n\nYakın zamanda hizmetinizde olacak. Takipte kalın! ✨")
            }
        }
    }
    
    private func themeDisplayName(_ theme: NotasyonTheme) -> String {
        switch theme {
        case .system:
            return "Sistem"
        case .light:
            return "Açık"
        case .dark:
            return "Koyu"
        case .energy:
            return "Enerjik"
        case .focus:
            return "Odaklanma"
        }
    }
    
    private func performStatsReset(scope: ResetScope) {
        guard var user = userViewModel.currentUser else { return }
        
        // Sıfırlama kapsamına göre kullanıcı verilerini sade bir şekilde temizle
        let calendar = Calendar.current
        let now = Date()
        
        for i in user.studyProgress.indices {
            // Test sonuçları
            user.studyProgress[i].testScores.removeAll { test in
                switch scope {
                case .daily:
                    return calendar.isDate(test.date, inSameDayAs: now)
                case .weekly:
                    return calendar.component(.weekOfYear, from: test.date) == calendar.component(.weekOfYear, from: now) && calendar.component(.yearForWeekOfYear, from: test.date) == calendar.component(.yearForWeekOfYear, from: now)
                case .monthly:
                    return calendar.component(.month, from: test.date) == calendar.component(.month, from: now) && calendar.component(.year, from: test.date) == calendar.component(.year, from: now)
                }
            }
            // Tamamlanma yüzdeleri (örnek: aynı kapsam için düşür)
            for (topicName, progress) in user.studyProgress[i].completedTopics {
                var newProgress = progress
                switch scope {
                case .daily: newProgress = max(0, progress - 0.05)
                case .weekly: newProgress = max(0, progress - 0.15)
                case .monthly: newProgress = max(0, progress - 0.30)
                }
                user.studyProgress[i].completedTopics[topicName] = newProgress
            }
            // Ustalık seviyesi yeniden hesapla
            let totalCorrect = user.studyProgress[i].testScores.reduce(0) { $0 + $1.correctAnswers }
            let totalQuestions = user.studyProgress[i].testScores.reduce(0) { $0 + $1.totalQuestions }
            user.studyProgress[i].masteryLevel = totalQuestions > 0 ? Double(totalCorrect) / Double(totalQuestions) : 0.0
        }
        userViewModel.updateUser(user)
    }
    
    // MARK: - Referral System Functions
    private func getReferralCode() -> String {
        if let savedCode = UserDefaults.standard.string(forKey: "user_referral_code") {
            return savedCode
        }
        
        // Generate a unique referral code
        let characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let referralCode = String((0..<6).map { _ in characters.randomElement()! })
        UserDefaults.standard.set(referralCode, forKey: "user_referral_code")
        return referralCode
    }
    
    private func getReferralCount() -> Int {
        return UserDefaults.standard.integer(forKey: "referral_count")
    }
    
    private func shareReferralCode() {
        let referralCode = getReferralCode()
        let referralMessage = """
        🎓 NotasyoN uygulamasını keşfet! 
        
        YKS hazırlığında en iyi arkadaşın olmaya hazır! 📚✨
        
        🎁 Benim referans kodumu kullan ve %5 indirim kazan:
        Kod: \(referralCode)
        
        📱 App Store'dan indir: [NotasyoN App Link]
        
        Birlikte başaralım! 💪🔥
        
        #YKS2024 #NotasyoN #StudyTogether
        """
        
        let activityController = UIActivityViewController(
            activityItems: [referralMessage],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootViewController = window.rootViewController {
            
            if let popover = activityController.popoverPresentationController {
                popover.sourceView = rootViewController.view
                popover.sourceRect = CGRect(x: rootViewController.view.bounds.midX, y: rootViewController.view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            
            rootViewController.present(activityController, animated: true)
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Notification permission granted")
                    // Schedule notifications after permission is granted
                    if self.notificationsEnabled && self.studyReminders {
                        self.scheduleStudyReminders()
                    }
                } else {
                    print("❌ Notification permission denied")
                    self.notificationsEnabled = false
                    // Show alert to user about notification importance
                    self.showNotificationPermissionAlert()
                }
            }
        }
    }
    
    private func showNotificationPermissionAlert() {
        let alert = UIAlertController(
            title: "Bildirim İzni Gerekli 📱",
            message: "Çalışma hatırlatmaları ve başarı bildirimleri için bildirim izni gerekiyor. Ayarlar'dan bildirimleri etkinleştirebilirsin.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Ayarları Aç", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Daha Sonra", style: .cancel))
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootViewController = window.rootViewController {
            rootViewController.present(alert, animated: true)
        }
    }
    
    private func loadNotificationSettings() {
        // Load from UserDefaults - Eğer ilk kez açılıyorsa default değerleri ayarla
        let defaults = UserDefaults.standard
        
        // Eğer daha önce ayarlanmamışsa default true yap
        if defaults.object(forKey: "notifications_enabled") == nil {
            defaults.set(true, forKey: "notifications_enabled")
            defaults.set(true, forKey: "study_reminders")
            defaults.set(true, forKey: "achievement_alerts")
            defaults.set(false, forKey: "weekly_reports")
            
            // Default reminder times
            let calendar = Calendar.current
            let now = Date()
            let defaultTime1 = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: now) ?? now
            let defaultTime2 = calendar.date(bySettingHour: 14, minute: 0, second: 0, of: now) ?? now
            let defaultTime3 = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: now) ?? now
            
            defaults.set(defaultTime1, forKey: "reminder_time_1")
            defaults.set(defaultTime2, forKey: "reminder_time_2")
            defaults.set(defaultTime3, forKey: "reminder_time_3")
            defaults.set(true, forKey: "reminder_enabled_1")
            defaults.set(false, forKey: "reminder_enabled_2")
            defaults.set(false, forKey: "reminder_enabled_3")
        }
        
        notificationsEnabled = defaults.bool(forKey: "notifications_enabled")
        studyReminders = defaults.bool(forKey: "study_reminders")
        achievementAlerts = defaults.bool(forKey: "achievement_alerts")
        weeklyReports = defaults.bool(forKey: "weekly_reports")
        
        // Load reminder settings
        reminderEnabled1 = defaults.bool(forKey: "reminder_enabled_1")
        reminderEnabled2 = defaults.bool(forKey: "reminder_enabled_2")
        reminderEnabled3 = defaults.bool(forKey: "reminder_enabled_3")
        reminderTime1 = defaults.object(forKey: "reminder_time_1") as? Date ?? Date()
        reminderTime2 = defaults.object(forKey: "reminder_time_2") as? Date ?? Date()
        reminderTime3 = defaults.object(forKey: "reminder_time_3") as? Date ?? Date()
    }
    
    private func saveNotificationSettings() {
        UserDefaults.standard.set(notificationsEnabled, forKey: "notifications_enabled")
        UserDefaults.standard.set(studyReminders, forKey: "study_reminders")
        UserDefaults.standard.set(achievementAlerts, forKey: "achievement_alerts")
        UserDefaults.standard.set(weeklyReports, forKey: "weekly_reports")
        
        // Save reminder times and states
        UserDefaults.standard.set(reminderEnabled1, forKey: "reminder_enabled_1")
        UserDefaults.standard.set(reminderEnabled2, forKey: "reminder_enabled_2")
        UserDefaults.standard.set(reminderEnabled3, forKey: "reminder_enabled_3")
        UserDefaults.standard.set(reminderTime1, forKey: "reminder_time_1")
        UserDefaults.standard.set(reminderTime2, forKey: "reminder_time_2")
        UserDefaults.standard.set(reminderTime3, forKey: "reminder_time_3")
        
        // Schedule notifications if enabled
        if notificationsEnabled && studyReminders {
            scheduleStudyReminders()
        }
    }
    
    // MARK: - Advanced Notification Scheduling
    private func scheduleStudyReminders() {
        let center = UNUserNotificationCenter.current()
        
        // Remove existing notifications
        center.removeAllPendingNotificationRequests()
        
        guard let user = userViewModel.currentUser else { return }
        
        // Schedule enabled reminders
        if reminderEnabled1 {
            scheduleReminder(at: reminderTime1, title: "📚 1. Çalışma Hatırlatması", body: createMotivationalMessage(for: user), identifier: "reminder_1")
        }
        
        if reminderEnabled2 {
            scheduleReminder(at: reminderTime2, title: "📚 2. Çalışma Hatırlatması", body: createMotivationalMessage(for: user), identifier: "reminder_2")
        }
        
        if reminderEnabled3 {
            scheduleReminder(at: reminderTime3, title: "📚 3. Çalışma Hatırlatması", body: createMotivationalMessage(for: user), identifier: "reminder_3")
        }
    }
    
    private func scheduleReminder(at time: Date, title: String, body: String, identifier: String) {
        let center = UNUserNotificationCenter.current()
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1
        
        // Create daily trigger
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("❌ Notification scheduling error: \(error)")
            } else {
                print("✅ Scheduled reminder: \(identifier) at \(time)")
            }
        }
    }
    
    private func createMotivationalMessage(for user: User) -> String {
        let dailyGoal = user.dailyStudyGoal
        let todayStudyTime = user.todayStudyTime
        
        let percentage = dailyGoal > 0 ? Int((todayStudyTime / dailyGoal) * 100) : 0
        
        var message = ""
        
        if percentage >= 100 {
            message = "🎉 Harika! Günlük hedefini tamamladın! Yarına da hazır mısın? 💪"
        } else if percentage >= 75 {
            message = "🔥 Süper ilerliyorsun! Günlük hedefinin %\(percentage)'ini tamamladın. Son dokunuşu yap! 🚀"
        } else if percentage >= 50 {
            message = "⚡ Yarı yoldasın! Günlük hedefinin %\(percentage)'ini tamamladın. Devam et! 📚"
        } else if percentage >= 25 {
            message = "🌟 Başlangıç yapmışsın! Günlük hedefinin %\(percentage)'ini tamamladın. Momentum kazan! 💫"
        } else {
            message = "🌱 Günlük hedefinin %\(percentage)'ini tamamladın. Küçük adımlarla büyük başarılar! 🌱"
        }
        
        return message
    }
    
    // MARK: - Support Functions
        private func openEmailSupport() {
        let email = "hcigdemkaraca@gmail.com"
        let subject = "NotasyoN Destek Talebi 📱"
        let deviceModel = UIDevice.current.model
        let systemVersion = UIDevice.current.systemVersion
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        
        let body = """
        Merhaba NotasyoN Destek Ekibi! 👋
        
        Uygulamanız ile ilgili bir destek talebim var:
        
        [Lütfen sorununuzu buraya detaylı olarak yazın]
        
        📱 Cihaz Bilgileri:
        • Model: \(deviceModel)
        • iOS Sürümü: \(systemVersion)  
        • Uygulama Sürümü: \(appVersion)
        • Tarih: \(DateFormatter.localizedString(from: Date(), dateStyle: .medium, timeStyle: .short))
        
        Teşekkürler! 🙏
        """
        
        // Create mailto URL with proper encoding
        let emailEncoded = email.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let subjectEncoded = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let bodyEncoded = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        let mailtoString = "mailto:\(emailEncoded)?subject=\(subjectEncoded)&body=\(bodyEncoded)"
        
        guard let url = URL(string: mailtoString) else {
            print("❌ Invalid mailto URL")
            return
        }
        
        // Check if Mail app is available
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url) { success in
                if success {
                    print("✅ Mail app opened successfully")
                } else {
                    print("❌ Failed to open Mail app")
                }
            }
        } else {
            print("❌ Mail app is not available on this device")
            // TODO: Show alert to user that Mail app is not configured
        }
    }
    
    private func exportUserDataAsPDF() {
        guard let user = userViewModel.currentUser else { return }
        
        // Create PDF document
        let pdfData = createUserDataPDF(for: user)
        
        // Save to temporary directory for better visibility in simulator
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("NotasyoN_UserData_\(Date().timeIntervalSince1970).pdf")
        
        do {
            try pdfData.write(to: tempURL)
            print("📄 PDF saved to: \(tempURL.path)")
            
            // Show PDF in a sheet for better simulator experience
            showPDFPreview(url: tempURL, data: pdfData)
            
        } catch {
            print("❌ PDF save error: \(error)")
            // Fallback to activity view controller
            let activityViewController = UIActivityViewController(activityItems: [pdfData], applicationActivities: nil)
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first,
               let rootViewController = window.rootViewController {
                activityViewController.popoverPresentationController?.sourceView = rootViewController.view
                rootViewController.present(activityViewController, animated: true)
            }
        }
    }
    
    private func showPDFPreview(url: URL, data: Data) {
        // Create PDF preview view controller
        let pdfDocument = PDFDocument(data: data)
        let pdfViewController = PDFViewController(document: pdfDocument, url: url)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootViewController = window.rootViewController {
            let navController = UINavigationController(rootViewController: pdfViewController)
            rootViewController.present(navController, animated: true)
        }
    }
    
    private func createUserDataPDF(for user: User) -> Data {
        let pdfMetaData = [
            kCGPDFContextCreator: "NotasyoN",
            kCGPDFContextAuthor: "Hatice Çiğdem Karaca",
            kCGPDFContextTitle: "NotasyoN Kullanıcı Verileri",
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4 size
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        return renderer.pdfData { context in
            context.beginPage()
            
            let cgContext = context.cgContext
            cgContext.saveGState()
            
            // Header
            let headerText = "NotasyoN\nKullanıcı Verileri"
            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black
            ]
            
            let headerRect = CGRect(x: 50, y: 50, width: pageRect.width - 100, height: 80)
            headerText.draw(in: headerRect, withAttributes: headerAttributes)
            
            // App Info
            let appInfoText = """
            Uygulama: NotasyoN
            Geliştirici: Hatice Çiğdem Karaca
            Rapor Tarihi: \(DateFormatter.localizedString(from: Date(), dateStyle: .long, timeStyle: .short))
            """
            
            let appInfoAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.gray
            ]
            
            let appInfoRect = CGRect(x: 50, y: 140, width: pageRect.width - 100, height: 60)
            appInfoText.draw(in: appInfoRect, withAttributes: appInfoAttributes)
            
            // User Info
            var yPosition: CGFloat = 220
            let bodyAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.black
            ]
            
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 16),
                .foregroundColor: UIColor.black
            ]
            
            let sections = [
                ("Kişisel Bilgiler", [
                    "İsim: \(user.name)",
                    "Sınav Türü: \(user.examType.rawValue)",
                    "Hedef Puan: \(Int(user.targetScore))",
                    "Sınav Tarihi: \(DateFormatter.localizedString(from: user.examDate, dateStyle: .long, timeStyle: .none))",
                    "Üyelik Tarihi: \(DateFormatter.localizedString(from: user.joinDate, dateStyle: .long, timeStyle: .none))"
                ]),
                ("Çalışma İstatistikleri", [
                    "Toplam Çalışma Süresi: \(userViewModel.formatStudyTime(user.totalStudyTime))",
                    "Bu Hafta Çalışma Süresi: \(userViewModel.formatStudyTime(user.thisWeekStudyTime))",
                    "Mevcut Çalışma Serisi: \(user.currentStudyStreak) gün",
                    "En Uzun Çalışma Serisi: \(user.longestStudyStreak) gün",
                    "Bu Hafta Çözülen Soru: \(user.thisWeekQuestionCount)",
                    "Bu Hafta Doğruluk Oranı: %\(String(format: "%.1f", user.thisWeekAccuracy))"
                ]),
                ("Çalışma Seansları", [
                    "Toplam Seans Sayısı: \(user.studySessions.count)",
                    "Son 7 Gün Seans: \(recentSessionsCount(user.studySessions, days: 7))",
                    "Son 30 Gün Seans: \(recentSessionsCount(user.studySessions, days: 30))"
                ])
            ]
            
            for (sectionTitle, items) in sections {
                // Section title
                let titleRect = CGRect(x: 50, y: yPosition, width: pageRect.width - 100, height: 25)
                sectionTitle.draw(in: titleRect, withAttributes: titleAttributes)
                yPosition += 30
                
                // Section items
                for item in items {
                    let itemRect = CGRect(x: 70, y: yPosition, width: pageRect.width - 120, height: 20)
                    item.draw(in: itemRect, withAttributes: bodyAttributes)
                    yPosition += 25
                }
                yPosition += 10
            }
            
            // Footer
            let footerText = "Bu rapor NotasyoN uygulaması tarafından otomatik olarak oluşturulmuştur."
            let footerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.italicSystemFont(ofSize: 10),
                .foregroundColor: UIColor.gray
            ]
            
            let footerRect = CGRect(x: 50, y: pageRect.height - 60, width: pageRect.width - 100, height: 20)
            footerText.draw(in: footerRect, withAttributes: footerAttributes)
            
            cgContext.restoreGState()
        }
    }
    
    private func recentSessionsCount(_ sessions: [StudySession], days: Int) -> Int {
        let calendar = Calendar.current
        let cutoffDate = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return sessions.filter { $0.date >= cutoffDate }.count
    }
}

struct EditProfileView: View {
    @ObservedObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var targetScore: Double = 450
    @State private var examDate = Date()
    @State private var selectedExamType: User.ExamType = .yks
    @State private var showingImagePicker = false
    @State private var pickedImage: UIImage?
    @State private var permissionDeniedAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Kişisel Bilgiler") {
                    HStack {
                        ZStack {
                            Circle().fill(NotasyonColors.secondaryBackground).frame(width: 72, height: 72)
                            if let pickedImage {
                                Image(uiImage: pickedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 72, height: 72)
                                    .clipShape(Circle())
                            } else if let path = userViewModel.currentUser?.avatarImagePath,
                                      let ui = UIImage(contentsOfFile: path) {
                                Image(uiImage: ui)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 72, height: 72)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(NotasyonColors.primary)
                            }
                        }
                        Button("Fotoğraf Seç") { requestPhotoPermissionAndPresentPicker() }
                            .buttonStyle(.bordered)
                            .tint(NotasyonColors.primary)
                    }
                    TextField("Ad Soyad", text: $name)
                    
                    Picker("Sınav Türü", selection: $selectedExamType) {
                        ForEach(User.ExamType.allCases, id: \.self) { examType in
                            Text(examType.rawValue).tag(examType)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section("Hedefler") {
                    VStack(alignment: .leading) {
                        Text("Hedef Puan: \(Int(targetScore))")
                            .font(.notasyonSubheadline)
                        
                        Slider(value: $targetScore, in: 200...500, step: 5)
                    }
                    
                    DatePicker(
                        "Sınav Tarihi",
                        selection: $examDate,
                        in: Date()...Date().addingTimeInterval(86400 * 365),
                        displayedComponents: .date
                    )
                }
            }
            .navigationTitle("Profili Düzenle")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        saveProfile()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                loadCurrentProfile()
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $pickedImage)
                    .ignoresSafeArea()
            }
            .alert("Fotoğraflara Erişim Gerekli", isPresented: $permissionDeniedAlert) {
                Button("İptal", role: .cancel) {}
                Button("Ayarları Aç") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            } message: {
                Text("Profil fotoğrafı seçmek için Fotoğraflar erişimine izin vermen gerekiyor.")
            }
        }
    }
    
    private func loadCurrentProfile() {
        guard let user = userViewModel.currentUser else { return }
        
        name = user.name
        targetScore = user.targetScore
        examDate = user.examDate
        selectedExamType = user.examType
    }
    
    private func saveProfile() {
        guard var user = userViewModel.currentUser else { return }
        
        user.name = name
        user.targetScore = targetScore
        user.examDate = examDate
        user.examType = selectedExamType
        if let pickedImage, let data = pickedImage.jpegData(compressionQuality: 0.9) {
            let filename = UUID().uuidString + ".jpg"
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(filename)
            try? data.write(to: url)
            user.avatarImagePath = url.path
        }
        
        userViewModel.updateUser(user)
    }
    
    private func requestPhotoPermissionAndPresentPicker() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            showingImagePicker = true
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        self.showingImagePicker = true
                    } else {
                        self.permissionDeniedAlert = true
                    }
                }
            }
        default:
            permissionDeniedAlert = true
        }
    }
}

// Basit görüntü seçici (PhotosUI'ya alternatif; UIImagePickerController sarmalayıcı)
struct ImagePicker: UIViewControllerRepresentable {
    @Environment(\.presentationMode) private var presentationMode
    @Binding var image: UIImage?
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let edited = info[.editedImage] as? UIImage {
                parent.image = edited
            } else if let original = info[.originalImage] as? UIImage {
                parent.image = original
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

struct AchievementsView: View {
    @ObservedObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                if let achievements = userViewModel.currentUser?.achievements, !achievements.isEmpty {
                    ForEach(achievements.sorted(by: { $0.dateEarned > $1.dateEarned })) { achievement in
                        achievementDetailRow(achievement)
                    }
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "star.circle")
                            .font(.system(size: 60))
                            .foregroundColor(NotasyonColors.secondaryText)
                        
                        Text("Henüz başarı yok")
                            .font(.notasyonTitle3)
                            .foregroundColor(NotasyonColors.text)
                        
                        Text("Çalışmaya devam et ve ilk başarını kazan!")
                            .font(.notasyonBody)
                            .foregroundColor(NotasyonColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Başarılarım")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func achievementDetailRow(_ achievement: Achievement) -> some View {
        HStack(spacing: 16) {
            Image(systemName: achievement.iconName)
                .font(.notasyonTitle2)
                .foregroundColor(achievementColor(for: achievement.type))
                .frame(width: 50, height: 50)
                .background(achievementColor(for: achievement.type).opacity(0.1))
                .cornerRadius(25)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(achievement.title)
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.text)
                
                Text(achievement.description)
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .lineLimit(3)
                
                Text(formatFullDate(achievement.dateEarned))
                    .font(.notasyonCaption)
                    .foregroundColor(NotasyonColors.tertiaryText)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
    
    private func achievementColor(for type: Achievement.AchievementType) -> Color {
        switch type {
        case .streak:
            return NotasyonColors.warning
        case .milestone:
            return NotasyonColors.primary
        case .improvement:
            return NotasyonColors.success
        case .challenge:
            return NotasyonColors.secondary
        case .special:
            return NotasyonColors.accent
        }
    }
    
    private func formatFullDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "dd MMMM yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - PDF Preview View Controller
class PDFViewController: UIViewController {
    let pdfDocument: PDFDocument?
    let fileURL: URL
    
    init(document: PDFDocument?, url: URL) {
        self.pdfDocument = document
        self.fileURL = url
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Kullanıcı Verileri"
        view.backgroundColor = .systemBackground
        
        // Add navigation bar buttons
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .action,
            target: self,
            action: #selector(sharePressed)
        )
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(donePressed)
        )
        
        // Create PDF view
        if let document = pdfDocument {
            let pdfView = PDFView()
            pdfView.document = document
            pdfView.autoScales = true
            pdfView.translatesAutoresizingMaskIntoConstraints = false
            
            view.addSubview(pdfView)
            
            NSLayoutConstraint.activate([
                pdfView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
                pdfView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                pdfView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                pdfView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
    }
    
    @objc private func sharePressed() {
        let activityController = UIActivityViewController(
            activityItems: [fileURL],
            applicationActivities: nil
        )
        
        if let popover = activityController.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }
        
        present(activityController, animated: true)
    }
    
    @objc private func donePressed() {
        dismiss(animated: true)
    }
}

// MARK: - View Modifiers for ProfileView Complexity Reduction
struct SheetsModifier: ViewModifier {
    @Binding var showingSettings: Bool
    @Binding var showingAchievements: Bool
    @Binding var showingEditProfile: Bool
    let userViewModel: UserViewModel
    
    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $showingSettings) {
                SettingsView(userViewModel: userViewModel)
            }
            .sheet(isPresented: $showingAchievements) {
                AchievementsView(userViewModel: userViewModel)
            }
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView(userViewModel: userViewModel)
            }
    }
}

struct AlertsModifier: ViewModifier {
    @Binding var showingResetWarning: Bool
    @Binding var showingLogoutAlert: Bool
    @Binding var resetWarningLevel: Int
    let getResetWarningTitle: () -> String
    let getResetButtonTitle: () -> String
    let getResetWarningMessage: () -> String
    let userViewModel: UserViewModel
    
    func body(content: Content) -> some View {
        content
            .alert(getResetWarningTitle(), isPresented: $showingResetWarning) {
                Button("Vazgeç", role: .cancel) { 
                    resetWarningLevel = 0
                }
                if resetWarningLevel >= 3 {
                    Button("EVET, SİFİRLA!", role: .destructive) {
                        userViewModel.resetUserStatistics()
                        resetWarningLevel = 0
                    }
                } else {
                    Button(getResetButtonTitle(), role: resetWarningLevel == 2 ? .destructive : nil) {
                        showingResetWarning = true
                    }
                }
            } message: {
                Text(getResetWarningMessage())
            }
            .alert("Çıkış Yap", isPresented: $showingLogoutAlert) {
                Button("İptal", role: .cancel) { }
                Button("Çıkış Yap", role: .destructive) {
                    userViewModel.logout()
                }
            } message: {
                Text("Hesabından çıkış yapmak istediğine emin misin?")
            }
    }
}

// MARK: - Fireworks Animation View
struct FireworksView: View {
    let message: String
    @Binding var isPresented: Bool
    @State private var animationPhase = 0
    @State private var sparkles: [FireworkParticle] = []
    
    var body: some View {
        ZStack {
            // Dark overlay
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissFireworks()
                }
            
            // Fireworks particles
            ForEach(sparkles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
                    .animation(.easeOut(duration: particle.duration), value: particle.opacity)
            }
            
            // Message card
            VStack(spacing: 20) {
                Text(message)
                    .font(.notasyonTitle.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                
                Button("Harika! 🎉") {
                    dismissFireworks()
                }
                .font(.notasyonCallout.weight(.semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(NotasyonColors.primary)
                .cornerRadius(25)
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
            .scaleEffect(animationPhase == 0 ? 0.1 : 1.0)
            .animation(.spring(response: 0.6, dampingFraction: 0.8, blendDuration: 0), value: animationPhase)
        }
        .onAppear {
            startFireworks()
        }
    }
    
    private func startFireworks() {
        withAnimation {
            animationPhase = 1
        }
        
        // Generate firework particles
        for i in 0..<50 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.05) {
                let particle = FireworkParticle()
                sparkles.append(particle)
                
                // Remove particle after animation
                DispatchQueue.main.asyncAfter(deadline: .now() + particle.duration) {
                    sparkles.removeAll { $0.id == particle.id }
                }
            }
        }
        
        // Auto dismiss after 4 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            dismissFireworks()
        }
    }
    
    private func dismissFireworks() {
        withAnimation(.easeOut(duration: 0.3)) {
            isPresented = false
        }
    }
}

struct FireworkParticle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let color: Color
    let opacity: Double
    let duration: Double
    
    init() {
        // Random position on screen
        self.position = CGPoint(
            x: CGFloat.random(in: 50...350),
            y: CGFloat.random(in: 100...600)
        )
        self.size = CGFloat.random(in: 4...12)
        
        // Vibrant colors
        let colors: [Color] = [
            .red, .orange, .yellow, .green, .blue, .purple, .pink,
            Color(hex: "#FFD700"), // Gold
            Color(hex: "#FF69B4"), // Hot Pink  
            Color(hex: "#00CED1"), // Dark Turquoise
            Color(hex: "#FF4500"), // Orange Red
            Color(hex: "#32CD32")  // Lime Green
        ]
        self.color = colors.randomElement() ?? .yellow
        self.opacity = Double.random(in: 0.3...1.0)
        self.duration = Double.random(in: 0.8...2.0)
    }
}

#Preview {
    ProfileView(userViewModel: UserViewModel())
}
