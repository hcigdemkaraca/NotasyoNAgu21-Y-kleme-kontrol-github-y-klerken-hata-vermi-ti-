import SwiftUI

struct StudyPlannerView: View {
    @ObservedObject var userViewModel: UserViewModel
    @ObservedObject var viewModel: StudyPlanViewModel
    
    @State private var selectedDate = Date()
    @State private var selectedSession: PlannedStudySession?
    @State private var showingPomodoroTimer = false
    @State private var calendarExpanded = false
    @State private var showingAddSession = false
    @State private var showingStudyPreferences = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Calendar section
                    calendarSection
                    
                    // Study sessions for selected date
                    sessionsSection
                    
                    // Study Stats
                    studyStatsSection
                    
                    // Pomodoro Timer Card
                    pomodoroCard
                }
                .padding(.horizontal)
            }
            .navigationTitle("Çalışma Planı")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            if let user = userViewModel.currentUser {
                                viewModel.loadStudyPlan(for: user)
                            }
                        }) {
                            Label("Planı Yenile", systemImage: "arrow.clockwise")
                        }
                        
                        Button(action: {
                            showingStudyPreferences = true
                        }) {
                            Label("Çalışma Tercihlerini Düzenle", systemImage: "slider.horizontal.3")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(item: $selectedSession) { session in
                SessionDetailView(session: session, viewModel: viewModel, userViewModel: userViewModel)
            }
            .sheet(isPresented: $showingPomodoroTimer) {
                PomodoroTimerView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingAddSession) {
                AddSessionView(userViewModel: userViewModel, viewModel: viewModel, selectedDate: selectedDate)
            }
            .sheet(isPresented: $showingStudyPreferences) {
                StudyPreferencesView(userViewModel: userViewModel)
            }
            .overlay(
                // Floating active session indicator
                activeSessionFloatingButton,
                alignment: .bottomTrailing
            )
        }
    }
    
    // MARK: - Calendar Section
    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: {
                withAnimation(.spring()) {
                    calendarExpanded.toggle()
                }
            }) {
                HStack {
                    Text("Takvim")
                        .font(.notasyonHeadline)
                        .foregroundColor(NotasyonColors.text)
                    
                    Spacer()
                    
                    Image(systemName: calendarExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(NotasyonColors.secondaryText)
                }
            }
            
            // Weekly calendar
            VStack(spacing: 12) {
                HStack {
                    let today = Calendar.current.startOfDay(for: Date())
                    
                    ForEach(-3..<4) { offset in
                        if let date = Calendar.current.date(byAdding: .day, value: offset, to: today) {
                            let isSelected = Calendar.current.isDate(selectedDate, inSameDayAs: date)
                            let isToday = Calendar.current.isDate(date, inSameDayAs: today)
                            
                            Button(action: {
                                selectedDate = date
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            }) {
                                VStack(spacing: 8) {
                                    Text(dayOfWeekAbbreviated(from: date))
                                        .font(.notasyonCaption)
                                        .foregroundColor(isSelected ? .white : NotasyonColors.secondaryText)
                                    
                                    Text("\(Calendar.current.component(.day, from: date))")
                                        .font(.notasyonHeadline)
                                        .foregroundColor(isSelected ? .white : (isToday ? NotasyonColors.primary : NotasyonColors.text))
                                    
                                    // Activity indicator
                                    Circle()
                                        .fill(hasActivity(on: date) ? NotasyonColors.primary : Color.clear)
                                        .frame(width: 6, height: 6)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(isSelected ? NotasyonColors.primary : Color.clear)
                                .cornerRadius(12)
                            }
                        }
                    }
                }
                
                if calendarExpanded {
                    // Month view could be added here in a real app
                    // For now we'll show a placeholder
                    Text("Aylık takvim görünümü")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Sessions Section
    private var sessionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Çalışma Seansları")
                .font(.notasyonHeadline)
                .foregroundColor(NotasyonColors.text)
            
            if let todayGoal = goalForSelectedDate() {
                ForEach(todayGoal.sessions) { session in
                    sessionCard(session)
                }
            } else {
                emptyStateView
            }
            
            // Add session button
            Button(action: {
                showingAddSession = true
            }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Özel Seans Ekle")
                }
                .font(.notasyonCallout)
                .foregroundColor(NotasyonColors.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(NotasyonColors.primary.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 40))
                .foregroundColor(NotasyonColors.secondaryText)
                .padding(.top, 10)
            
            Text("Bu tarihte planlanmış bir çalışma seansı yok")
                .font(.notasyonBody)
                .foregroundColor(NotasyonColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Text("Günlük çalışma planı oluşturmak için aşağıdaki butona tıklayabilirsin")
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.tertiaryText)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
    
    private func sessionCard(_ session: PlannedStudySession) -> some View {
        Button(action: {
            selectedSession = session
        }) {
            HStack(spacing: 15) {
                // Status indicator
                ZStack {
                    Circle()
                        .stroke(session.isCompleted ? NotasyonColors.success.opacity(0.3) : NotasyonColors.primary.opacity(0.3), lineWidth: 2)
                        .frame(width: 40, height: 40)
                    
                    if session.isBreak {
                        Image(systemName: "cup.and.saucer")
                            .foregroundColor(NotasyonColors.secondary)
                            .font(.system(size: 16))
                    } else if session.isCompleted {
                        Image(systemName: "checkmark")
                            .foregroundColor(NotasyonColors.success)
                            .font(.system(size: 16, weight: .semibold))
                    } else {
                        Text(formatDuration(session.duration))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(NotasyonColors.primary)
                    }
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    if session.isBreak {
                        Text("Mola")
                            .font(.notasyonHeadline)
                            .foregroundColor(NotasyonColors.secondary)
                    } else {
                        HStack(spacing: 8) {
                            Text(session.topic?.name ?? "Konu")
                                .font(.notasyonHeadline)
                                .foregroundColor(session.isCompleted ? NotasyonColors.secondaryText : NotasyonColors.text)
                                .strikethrough(session.isCompleted)
                            
                            // Active session indicator
                            if viewModel.currentSession?.id == session.id && viewModel.isSessionActive {
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(NotasyonColors.success)
                                        .frame(width: 6, height: 6)
                                        .scaleEffect(1.2)
                                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: viewModel.isSessionActive)
                                    
                                    Text("Aktif")
                                        .font(.notasyonCaption.weight(.medium))
                                        .foregroundColor(NotasyonColors.success)
                                }
                            }
                        }
                        
                        HStack(spacing: 6) {
                            Text(session.subject?.name ?? "")
                                .font(.notasyonSubheadline)
                                .foregroundColor(NotasyonColors.tertiaryText)
                            
                            if session.recommendedQuestions > 0 {
                                Text("•")
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                
                                Text("\(session.recommendedQuestions) soru")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.tertiaryText)
                            }
                            
                            // Show elapsed time if session is active
                            if viewModel.currentSession?.id == session.id && viewModel.isSessionActive {
                                Text("•")
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                
                                Text(formatElapsedTime(viewModel.elapsedTime))
                                    .font(.notasyonCaption.weight(.medium))
                                    .foregroundColor(NotasyonColors.primary)
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Action buttons
                if !session.isCompleted && !session.isBreak {
                    Button(action: {
                        startSession(session)
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }) {
                        Image(systemName: viewModel.currentSession?.id == session.id && viewModel.isSessionActive ? "pause.fill" : "play.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .semibold))
                            .frame(width: 40, height: 40)
                            .background(
                                Circle()
                                    .fill(viewModel.currentSession?.id == session.id && viewModel.isSessionActive ? 
                                          NotasyonColors.warning : NotasyonColors.primary)
                            )
                            .scaleEffect(viewModel.currentSession?.id == session.id && viewModel.isSessionActive ? 1.1 : 1.0)
                            .animation(.easeInOut(duration: 0.2), value: viewModel.isSessionActive)
                    }
                    .buttonStyle(BorderlessButtonStyle())
                }
            }
            .padding()
            .background(session.isBreak ? NotasyonColors.secondary.opacity(0.05) : NotasyonColors.background)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Study Stats Section
    private var studyStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Çalışma İstatistikleri")
                .font(.notasyonHeadline)
                .foregroundColor(NotasyonColors.text)
            
            HStack(spacing: 12) {
                // Daily study time
                VStack(alignment: .leading, spacing: 4) {
                    Text("Bugün")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    Text(formatDuration(dailyStudyTime()))
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("Çalışma süresi")
                        .font(.notasyonCaption2)
                        .foregroundColor(NotasyonColors.tertiaryText)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.secondaryBackground)
                .cornerRadius(12)
                
                // Completion rate
                VStack(alignment: .leading, spacing: 4) {
                    Text("Bu Hafta")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    Text("%\(Int(weeklyCompletionRate() * 100))")
                        .font(.notasyonTitle3.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("Tamamlanma oranı")
                        .font(.notasyonCaption2)
                        .foregroundColor(NotasyonColors.tertiaryText)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(NotasyonColors.secondaryBackground)
                .cornerRadius(12)
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Pomodoro Card
    private var pomodoroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pomodoro Zamanlayıcı")
                .font(.notasyonHeadline)
                .foregroundColor(NotasyonColors.text)
            
            HStack(alignment: .center, spacing: 20) {
                // Timer display
                VStack(spacing: 0) {
                    Text("\(viewModel.pomodoroMinutes):\(viewModel.pomodoroSeconds < 10 ? "0" : "")\(viewModel.pomodoroSeconds)")
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .foregroundColor(NotasyonColors.primary)
                        .monospacedDigit()
                    
                    Text(viewModel.pomodoroRounds % 2 == 0 ? "Çalışma" : "Mola")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                }
                .frame(width: 100)
                
                // Controls
                VStack(spacing: 12) {
                    Button(action: {
                        if viewModel.isPomodoroActive {
                            viewModel.stopPomodoro()
                        } else {
                            viewModel.startPomodoro()
                        }
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }) {
                        Text(viewModel.isPomodoroActive ? "Durdur" : "Başlat")
                            .font(.notasyonCallout.weight(.semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(viewModel.isPomodoroActive ? NotasyonColors.error : NotasyonColors.primary)
                            .cornerRadius(12)
                    }
                    
                    Button(action: {
                        showingPomodoroTimer = true
                    }) {
                        Text("Detaylı Timer")
                            .font(.notasyonCallout)
                            .foregroundColor(NotasyonColors.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(NotasyonColors.primary.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
            .background(NotasyonColors.secondaryBackground)
            .cornerRadius(12)
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Helper Methods
    private func dayOfWeekAbbreviated(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "E"
        return formatter.string(from: date)
    }
    
    private func hasActivity(on date: Date) -> Bool {
        if let plan = viewModel.studyPlan {
            return plan.dailyGoals.contains { goal in
                Calendar.current.isDate(goal.date, inSameDayAs: date) && !goal.sessions.isEmpty
            }
        }
        return false
    }
    
    private func goalForSelectedDate() -> DailyGoal? {
        viewModel.studyPlan?.dailyGoals.first { goal in
            Calendar.current.isDate(goal.date, inSameDayAs: selectedDate)
        }
    }
    
    private func dailyStudyTime() -> TimeInterval {
        // In a real app, would calculate from actual completed sessions
        if let goal = goalForSelectedDate() {
            let completedSessions = goal.sessions.filter { $0.isCompleted && !$0.isBreak }
            return completedSessions.reduce(0) { $0 + $1.duration }
        }
        return 0
    }
    
    private func weeklyCompletionRate() -> Double {
        // In a real app, would calculate from actual completed sessions across the week
        if let plan = viewModel.studyPlan {
            let today = Calendar.current.startOfDay(for: Date())
            let weekStart = Calendar.current.date(byAdding: .day, value: -6, to: today) ?? today
            
            let weeklyGoals = plan.dailyGoals.filter { goal in
                let goalDate = Calendar.current.startOfDay(for: goal.date)
                return goalDate >= weekStart && goalDate <= today
            }
            
            if weeklyGoals.isEmpty { return 0 }
            
            let totalSessions = weeklyGoals.reduce(0) { $0 + $1.sessions.filter { !$0.isBreak }.count }
            let completedSessions = weeklyGoals.reduce(0) { $0 + $1.sessions.filter { $0.isCompleted && !$0.isBreak }.count }
            
            return totalSessions > 0 ? Double(completedSessions) / Double(totalSessions) : 0
        }
        return 0.6 // Demo value
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)sa \(minutes)dk"
        } else {
            return "\(minutes)dk"
        }
    }
    
    private func formatElapsedTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
    
    private func startSession(_ session: PlannedStudySession) {
        if viewModel.currentSession?.id == session.id && viewModel.isSessionActive {
            // Pause current session
            print("⏸️ Pausing current session")
            viewModel.pauseSession()
        } else {
            // Start new session
            print("▶️ Starting new session: \(session.subject?.name ?? "Unknown")")
            viewModel.startSession(session)
        }
    }
    
    // MARK: - Active Session Floating Button
    @ViewBuilder
    private var activeSessionFloatingButton: some View {
        if viewModel.isSessionActive, let currentSession = viewModel.currentSession {
            Button(action: {
                selectedSession = currentSession
            }) {
                VStack(spacing: 4) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(NotasyonColors.success)
                            .frame(width: 8, height: 8)
                            .scaleEffect(1.5)
                            .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: viewModel.isSessionActive)
                        
                        Text(formatElapsedTime(viewModel.elapsedTime))
                            .font(.notasyonCaption.weight(.bold))
                            .foregroundColor(.white)
                            .monospacedDigit()
                    }
                    
                    Text(currentSession.topic?.name ?? "Çalışma")
                        .font(.notasyonCaption2)
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(1)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(NotasyonColors.primary.gradient)
                        .shadow(color: NotasyonColors.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                )
            }
            .padding(.trailing, 20)
            .padding(.bottom, 100)
            .transition(.scale.combined(with: .opacity))
        }
    }
}

// MARK: - Detail Views
struct SessionDetailView: View {
    let session: PlannedStudySession
    @ObservedObject var viewModel: StudyPlanViewModel
    @ObservedObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingQuestionBank = false
    @State private var timer: Timer?
    @State private var elapsedSeconds: TimeInterval = 0
    @State private var isRunning = false
    @State private var customDurationMinutes: Int = 30
    @State private var customQuestionCount: Int = 10
    @State private var correctAnswers: Int = 0
    @State private var wrongAnswers: Int = 0
    @State private var showingQuestionCountSheet = false
    @State private var finalQuestionCount: Int = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Session header
                    VStack(spacing: 12) {
                        Image(systemName: session.isBreak ? "cup.and.saucer.fill" : "book.fill")
                            .font(.system(size: 40))
                            .foregroundColor(session.isBreak ? NotasyonColors.secondary : NotasyonColors.primary)
                            .padding(.vertical)
                        
                        Text(session.isBreak ? "Mola" : (session.topic?.name ?? "Konu"))
                            .font(.notasyonTitle)
                            .foregroundColor(NotasyonColors.text)
                            .multilineTextAlignment(.center)
                        
                        if !session.isBreak {
                            Text(session.subject?.name ?? "")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.secondaryText)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(16)
                    
                    // Session details
                    VStack(alignment: .leading, spacing: 16) {
                        if !session.isBreak {
                            // Topic difficulty
                            detailRow(
                                title: "Zorluk Seviyesi",
                                value: String(repeating: "⭐️", count: session.topic?.difficultyLevel ?? 3)
                            )
                            
                            // Importance
                            detailRow(
                                title: "Önem Derecesi",
                                value: String(repeating: "🎯", count: session.topic?.importance ?? 4)
                            )
                            
                            // Duration
                            detailRow(
                                title: "Önerilen Çalışma Süresi",
                                value: formatDuration(session.duration)
                            )
                            
                            // Questions
                            if session.recommendedQuestions > 0 {
                                detailRow(
                                    title: "Önerilen Soru Sayısı",
                                    value: "\(session.recommendedQuestions) soru"
                                )
                            }
                        } else {
                            // Break duration
                            detailRow(
                                title: "Mola Süresi",
                                value: formatDuration(session.duration)
                            )
                            
                            // Break tip
                            detailRow(
                                title: "Öneri",
                                value: "Kısa bir yürüyüş yap, su iç veya gözlerini dinlendir."
                            )
                        }
                    }
                    .padding()
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(16)
                    
                    // User customization for duration and question count
                    if !session.isBreak {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Kendi Tercihini Belirle")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            HStack {
                                Text("Süre")
                                    .font(.notasyonSubheadline)
                                    .foregroundColor(NotasyonColors.secondaryText)
                                Spacer()
                                Text("\(customDurationMinutes) dakika")
                                    .font(.notasyonSubheadline.weight(.medium))
                                    .foregroundColor(NotasyonColors.text)
                            }
                            Stepper(value: $customDurationMinutes, in: 10...120, step: 5) {
                                EmptyView()
                            }
                            
                            HStack {
                                Text("Soru Sayısı")
                                    .font(.notasyonSubheadline)
                                    .foregroundColor(NotasyonColors.secondaryText)
                                Spacer()
                                Text("\(customQuestionCount) soru")
                                    .font(.notasyonSubheadline.weight(.medium))
                                    .foregroundColor(NotasyonColors.text)
                            }
                            Stepper(value: $customQuestionCount, in: 5...60, step: 5) {
                                EmptyView()
                            }
                            
                            Button(action: {
                                var updated = session
                                updated.duration = TimeInterval(customDurationMinutes * 60)
                                updated.recommendedQuestions = customQuestionCount
                                viewModel.updateSessionInPlanExternal(updated)
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            }) {
                                Text("Uygula")
                                    .font(.notasyonCallout.weight(.semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(NotasyonColors.primary)
                                    .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(NotasyonColors.secondaryBackground)
                        .cornerRadius(16)
                    }
                    
                    // Timer section
                    if !session.isBreak && !session.isCompleted {
                        VStack(spacing: 16) {
                            Text("Kronometre")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text(formatTimerDuration(elapsedSeconds))
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(NotasyonColors.primary)
                                .monospacedDigit()
                                .frame(maxWidth: .infinity)
                            
                            HStack(spacing: 20) {
                                Button(action: {
                                    if isRunning {
                                        stopTimer()
                                    } else {
                                        startTimer()
                                    }
                                }) {
                                    Text(isRunning ? "Durdur" : "Başlat")
                                        .font(.notasyonCallout.weight(.semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(isRunning ? NotasyonColors.error : NotasyonColors.primary)
                                        .cornerRadius(12)
                                }
                                
                                Button(action: {
                                    resetTimer()
                                }) {
                                    Text("Sıfırla")
                                        .font(.notasyonCallout.weight(.semibold))
                                        .foregroundColor(NotasyonColors.primary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(NotasyonColors.primary.opacity(0.1))
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding()
                        .background(NotasyonColors.secondaryBackground)
                        .cornerRadius(16)
                    }
                    
                    // Question Counter (only for non-break sessions)
                    if !session.isBreak {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Soru Takibi")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // Answer counters display
                            HStack(spacing: 20) {
                                VStack {
                                    Text("\(correctAnswers)")
                                        .font(.notasyonTitle.bold())
                                        .foregroundColor(NotasyonColors.success)
                                    Text("Doğru")
                                        .font(.notasyonCaption)
                                        .foregroundColor(NotasyonColors.secondaryText)
                                }
                                
                                VStack {
                                    Text("\(wrongAnswers)")
                                        .font(.notasyonTitle.bold())
                                        .foregroundColor(NotasyonColors.error)
                                    Text("Yanlış")
                                        .font(.notasyonCaption)
                                        .foregroundColor(NotasyonColors.secondaryText)
                                }
                                
                                VStack {
                                    Text("\(correctAnswers + wrongAnswers)")
                                        .font(.notasyonTitle.bold())
                                        .foregroundColor(NotasyonColors.primary)
                                    Text("Toplam")
                                        .font(.notasyonCaption)
                                        .foregroundColor(NotasyonColors.secondaryText)
                                }
                            }
                            
                            // Answer buttons
                            HStack(spacing: 12) {
                                Button(action: {
                                    correctAnswers += 1
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }) {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.white)
                                        Text("Doğru")
                                            .font(.notasyonCallout.weight(.semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(NotasyonColors.success.gradient)
                                    .cornerRadius(12)
                                }
                                
                                Button(action: {
                                    wrongAnswers += 1
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                }) {
                                    HStack {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.white)
                                        Text("Yanlış")
                                            .font(.notasyonCallout.weight(.semibold))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(NotasyonColors.error.gradient)
                                    .cornerRadius(12)
                                }
                            }
                            
                            // Reset button
                            Button(action: {
                                correctAnswers = 0
                                wrongAnswers = 0
                            }) {
                                Text("Sıfırla")
                                    .font(.notasyonCaption.weight(.medium))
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
                    
                    // Quick Actions
                    VStack(spacing: 16) {
                        // Break button
                        Button(action: {
                            viewModel.addBreakSession(duration: 10) // 10 dakika mola
                        }) {
                            HStack {
                                Image(systemName: "cup.and.saucer.fill")
                                    .foregroundColor(.white)
                                Text("10 Dakika Mola Ekle")
                                    .font(.notasyonCallout.weight(.semibold))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding()
                            .background(NotasyonColors.secondary.gradient)
                            .cornerRadius(12)
                        }
                        
                        // Short break button
                        Button(action: {
                            viewModel.addBreakSession(duration: 5) // 5 dakika mola
                        }) {
                            HStack {
                                Image(systemName: "pause.fill")
                                    .foregroundColor(.white)
                                Text("5 Dakika Kısa Mola")
                                    .font(.notasyonCallout.weight(.semibold))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding()
                            .background(NotasyonColors.warning.gradient)
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(16)
                    
                    // Topic change picker
                    if !session.isBreak {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Konuyu Değiştir")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Picker("Konu", selection: Binding(get: {
                                session.topic
                            }, set: { newTopic in
                                guard let newTopic = newTopic else { return }
                                var updated = session
                                updated.topic = newTopic
                                viewModel.updateSessionInPlanExternal(updated)
                            })) {
                                if let subject = session.subject {
                                    ForEach(subject.topics) { topic in
                                        Text(topic.name).tag(topic as Topic?)
                                    }
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                        .padding()
                        .background(NotasyonColors.secondaryBackground)
                        .cornerRadius(16)
                    }
                    
                    // Action buttons
                    HStack(spacing: 12) {
                        if !session.isBreak && !session.isCompleted {
                            // Back to study planner button
                            Button(action: {
                                dismiss()  // Go back to StudyPlannerView
                            }) {
                                Text("Sorulara Git")
                                    .font(.notasyonCallout.weight(.semibold))
                                    .foregroundColor(NotasyonColors.secondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(NotasyonColors.secondary.opacity(0.1))
                                    .cornerRadius(12)
                            }
                            
                            // Complete button
                            Button(action: {
                                finalQuestionCount = correctAnswers + wrongAnswers
                                showingQuestionCountSheet = true
                            }) {
                                Text("Tamamla")
                                    .font(.notasyonCallout.weight(.semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(NotasyonColors.success)
                                    .cornerRadius(12)
                            }
                        } else if session.isBreak && !session.isCompleted {
                            // Complete break button
                            Button(action: {
                                viewModel.completeStudySession()
                                dismiss()
                            }) {
                                Text("Molayı Bitir")
                                    .font(.notasyonCallout.weight(.semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(NotasyonColors.secondary)
                                    .cornerRadius(12)
                            }
                        } else {
                            // Session already completed
                            Text("Bu çalışma seansı tamamlandı")
                                .font(.notasyonCallout)
                                .foregroundColor(NotasyonColors.success)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(NotasyonColors.success.opacity(0.1))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.top, 10)
                }
                .padding()
            }
            .navigationTitle(session.isBreak ? "Mola Zamanı" : "Çalışma Seansı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button(role: .destructive) {
                            // Delete session
                            viewModel.deleteSession(session)
                            dismiss()
                        } label: {
                            Label("Seansı Sil", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(NotasyonColors.primary)
                    }
                }
            }
        }
        .onDisappear {
            stopTimer()
        }
        .onAppear {
            customDurationMinutes = max(10, Int(session.duration) / 60)
            customQuestionCount = max(5, session.recommendedQuestions)
        }
        .sheet(isPresented: $showingQuestionCountSheet) {
            QuestionCountInputView(
                finalQuestionCount: $finalQuestionCount,
                correctAnswers: correctAnswers,
                wrongAnswers: wrongAnswers,
                onComplete: {
                    viewModel.completeStudySessionWithQuestions(
                        correctAnswers: correctAnswers,
                        wrongAnswers: wrongAnswers,
                        totalQuestions: finalQuestionCount
                    )
                    dismiss()
                }
            )
        }
    }
    
    private func detailRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.notasyonSubheadline)
                .foregroundColor(NotasyonColors.secondaryText)
            
            Spacer()
            
            Text(value)
                .font(.notasyonSubheadline.weight(.medium))
                .foregroundColor(NotasyonColors.text)
        }
    }
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours) saat \(minutes) dakika"
        } else {
            return "\(minutes) dakika"
        }
    }
    
    private func formatTimerDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%02d:%02d", minutes, secs)
        }
    }
    
    private func startTimer() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            elapsedSeconds += 1
        }
    }
    
    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func resetTimer() {
        stopTimer()
        elapsedSeconds = 0
    }
}

struct PomodoroTimerView: View {
    @ObservedObject var viewModel: StudyPlanViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMinutes = 25
    @State private var selectedSeconds = 0
    
    let availableMinutes = [15, 20, 25, 30, 35, 40, 45, 50, 55, 60]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    // Timer display
                    ZStack {
                        Circle()
                            .stroke(NotasyonColors.primary.opacity(0.1), lineWidth: 20)
                            .frame(width: 250, height: 250)
                        
                        Circle()
                            .trim(from: 0, to: viewModel.isPomodoroActive ? 
                                  CGFloat(Double(viewModel.pomodoroSeconds + viewModel.pomodoroMinutes * 60) / Double(selectedMinutes * 60)) : 1)
                            .stroke(NotasyonColors.primary, lineWidth: 20)
                            .frame(width: 250, height: 250)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1), value: viewModel.pomodoroSeconds)
                        
                        VStack(spacing: 8) {
                            Text("\(viewModel.pomodoroMinutes):\(viewModel.pomodoroSeconds < 10 ? "0" : "")\(viewModel.pomodoroSeconds)")
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(NotasyonColors.primary)
                                .monospacedDigit()
                            
                            Text(viewModel.pomodoroRounds % 2 == 0 ? "Çalışma" : "Mola")
                                .font(.notasyonBody)
                                .foregroundColor(NotasyonColors.secondaryText)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Round counter
                    HStack(spacing: 16) {
                        Label("Toplam Tur", systemImage: "repeat")
                            .font(.notasyonBody)
                            .foregroundColor(NotasyonColors.secondaryText)
                        
                        Spacer()
                        
                        Text("\(viewModel.pomodoroRounds)")
                            .font(.notasyonBody.weight(.semibold))
                            .foregroundColor(NotasyonColors.text)
                    }
                    .padding(.horizontal)
                }
                
                // Timer controls
                VStack(spacing: 20) {
                    if !viewModel.isPomodoroActive {
                        // Duration picker
                        HStack {
                            Text("Süre")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.text)
                            
                            Spacer()
                            
                            Picker("", selection: $selectedMinutes) {
                                ForEach(availableMinutes, id: \.self) { minute in
                                    Text("\(minute) dk").tag(minute)
                                }
                            }
                            .pickerStyle(WheelPickerStyle())
                            .frame(width: 100)
                            .clipped()
                        }
                        .padding(.horizontal)
                    }
                    
                    // Buttons
                    HStack(spacing: 16) {
                        Button(action: {
                            if viewModel.isPomodoroActive {
                                viewModel.stopPomodoro()
                            } else {
                                viewModel.pomodoroMinutes = selectedMinutes
                                viewModel.pomodoroSeconds = selectedSeconds
                                viewModel.startPomodoro()
                            }
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        }) {
                            Text(viewModel.isPomodoroActive ? "Durdur" : "Başlat")
                                .font(.notasyonCallout.weight(.semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(viewModel.isPomodoroActive ? NotasyonColors.error : NotasyonColors.primary)
                                .cornerRadius(12)
                        }
                        
                        Button(action: {
                            viewModel.resetPomodoro()
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }) {
                            Text("Sıfırla")
                                .font(.notasyonCallout.weight(.semibold))
                                .foregroundColor(NotasyonColors.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(NotasyonColors.primary.opacity(0.1))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
                
                // Pomodoro info
                VStack(alignment: .leading, spacing: 12) {
                    Text("Pomodoro Tekniği")
                        .font(.notasyonHeadline)
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("1. 25 dakika yoğun çalışma\n2. 5 dakika kısa mola\n3. Her 4 turdan sonra 15-30 dakika uzun mola")
                        .font(.notasyonBody)
                        .foregroundColor(NotasyonColors.secondaryText)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(NotasyonColors.secondaryBackground)
                .cornerRadius(16)
                .padding(.horizontal)
            }
            .navigationTitle("Pomodoro Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct AddSessionView: View {
    @ObservedObject var userViewModel: UserViewModel
    @ObservedObject var viewModel: StudyPlanViewModel
    let selectedDate: Date
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedSubject: Subject?
    @State private var selectedTopic: Topic?
    @State private var duration: Double = 1800 // 30 minutes
    @State private var sessionTitle = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Seans Bilgileri") {
                    TextField("Seans Başlığı", text: $sessionTitle)
                    
                    Picker("Ders", selection: $selectedSubject) {
                        Text("Ders Seçin").tag(nil as Subject?)
                        if let subjects = userViewModel.currentUser?.studyProgress.map({ $0.subject }) {
                            ForEach(subjects) { subject in
                                Text(subject.name).tag(subject as Subject?)
                            }
                        }
                    }
                    
                    if let subject = selectedSubject {
                        Picker("Konu", selection: $selectedTopic) {
                            Text("Konu Seçin").tag(nil as Topic?)
                            ForEach(subject.topics) { topic in
                                Text(topic.name).tag(topic as Topic?)
                            }
                        }
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Süre: \(Int(duration / 60)) dakika")
                            .font(.notasyonSubheadline)
                        
                        Slider(value: $duration, in: 900...7200, step: 300) // 15 min to 2 hours
                    }
                }
                
                Section {
                    Button(action: {
                        addCustomSession()
                        dismiss()
                    }) {
                        Text("Seans Ekle")
                            .font(.notasyonCallout.weight(.semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(NotasyonColors.primary)
                            .cornerRadius(12)
                    }
                    .disabled(sessionTitle.isEmpty)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Özel Seans Ekle")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func addCustomSession() {
        let newSession = PlannedStudySession(
            subject: selectedSubject,
            topic: selectedTopic,
            duration: duration
        )
        
        // Add to today's goal or create a new one
        if var plan = viewModel.studyPlan {
            if let goalIndex = plan.dailyGoals.firstIndex(where: { 
                Calendar.current.isDate($0.date, inSameDayAs: selectedDate) 
            }) {
                plan.dailyGoals[goalIndex].sessions.append(newSession)
            } else {
                let newGoal = DailyGoal(date: selectedDate, sessions: [newSession])
                plan.dailyGoals.append(newGoal)
            }
            viewModel.studyPlan = plan
        }
    }
}

struct StudyPreferencesView: View {
    @ObservedObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var dailyStudyGoal: Double = 3.0 // hours
    @State private var preferredStartTime = Date()
    @State private var breakDuration: Double = 15.0 // minutes
    @State private var sessionDuration: Double = 45.0 // minutes
    @State private var enableReminders = true
    
    var body: some View {
        NavigationView {
            Form {
                Section("Günlük Hedefler") {
                    VStack(alignment: .leading) {
                        Text("Günlük Çalışma Hedefi: \(Int(dailyStudyGoal)) saat")
                            .font(.notasyonSubheadline)
                        
                        Slider(value: $dailyStudyGoal, in: 1...8, step: 0.5)
                    }
                    
                    DatePicker("Tercih Edilen Başlangıç Saati", selection: $preferredStartTime, displayedComponents: .hourAndMinute)
                }
                
                Section("Seans Ayarları") {
                    VStack(alignment: .leading) {
                        Text("Varsayılan Seans Süresi: \(Int(sessionDuration)) dakika")
                            .font(.notasyonSubheadline)
                        
                        Slider(value: $sessionDuration, in: 15...90, step: 15)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Mola Süresi: \(Int(breakDuration)) dakika")
                            .font(.notasyonSubheadline)
                        
                        Slider(value: $breakDuration, in: 5...30, step: 5)
                    }
                }
                
                Section("Bildirimler") {
                    Toggle("Çalışma Hatırlatmaları", isOn: $enableReminders)
                }
                
                Section {
                    Button(action: {
                        savePreferences()
                        dismiss()
                    }) {
                        Text("Kaydet")
                            .font(.notasyonCallout.weight(.semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(NotasyonColors.primary)
                            .cornerRadius(12)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Çalışma Tercihleri")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadCurrentPreferences()
            }
        }
    }
    
    private func loadCurrentPreferences() {
        if let user = userViewModel.currentUser {
            dailyStudyGoal = user.dailyStudyGoal / 3600 // Convert seconds to hours
        }
    }
    
    private func savePreferences() {
        guard var user = userViewModel.currentUser else { return }
        user.dailyStudyGoal = dailyStudyGoal * 3600 // Convert hours to seconds
        userViewModel.updateUser(user)
    }
}

// MARK: - Question Count Input View
struct QuestionCountInputView: View {
    @Binding var finalQuestionCount: Int
    let correctAnswers: Int
    let wrongAnswers: Int
    let onComplete: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var customQuestionCount: Int = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: "questionmark.diamond.fill")
                        .font(.system(size: 50))
                        .foregroundColor(NotasyonColors.primary)
                    
                    Text("Soru Sayısını Belirle")
                        .font(.notasyonTitle.bold())
                        .foregroundColor(NotasyonColors.text)
                    
                    Text("Bu seansda kaç soru çözdün?")
                        .font(.notasyonBody)
                        .foregroundColor(NotasyonColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 30)
                
                VStack(spacing: 20) {
                    // Current answers display
                    HStack(spacing: 30) {
                        VStack {
                            Text("\(correctAnswers)")
                                .font(.notasyonTitle.bold())
                                .foregroundColor(NotasyonColors.success)
                            Text("Doğru")
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.secondaryText)
                        }
                        
                        VStack {
                            Text("\(wrongAnswers)")
                                .font(.notasyonTitle.bold())
                                .foregroundColor(NotasyonColors.error)
                            Text("Yanlış")
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.secondaryText)
                        }
                        
                        VStack {
                            Text("\(correctAnswers + wrongAnswers)")
                                .font(.notasyonTitle.bold())
                                .foregroundColor(NotasyonColors.primary)
                            Text("Takip Edilen")
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.secondaryText)
                        }
                    }
                    .padding()
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(16)
                    
                    // Question count input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Toplam Soru Sayısı")
                            .font(.notasyonHeadline)
                            .foregroundColor(NotasyonColors.text)
                        
                        HStack {
                            Stepper(value: $customQuestionCount, in: (correctAnswers + wrongAnswers)...200) {
                                TextField("Soru sayısı", value: $customQuestionCount, formatter: NumberFormatter())
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .keyboardType(.numberPad)
                            }
                        }
                        
                        Text("Minimum: \(correctAnswers + wrongAnswers) (takip edilen)")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.tertiaryText)
                    }
                    .padding()
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(16)
                    
                    Spacer()
                    
                    // Action buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            finalQuestionCount = customQuestionCount
                            onComplete()
                        }) {
                            Text("Seansı Tamamla")
                                .font(.notasyonCallout.weight(.semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(NotasyonColors.success)
                                .cornerRadius(12)
                        }
                        .disabled(customQuestionCount < (correctAnswers + wrongAnswers))
                        
                        Button(action: {
                            dismiss()
                        }) {
                            Text("İptal")
                                .font(.notasyonCallout.weight(.medium))
                                .foregroundColor(NotasyonColors.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(NotasyonColors.primary.opacity(0.1))
                                .cornerRadius(12)
                        }
                    }
                }
            }
            .padding()
            .navigationTitle("Soru Sayısı")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            customQuestionCount = max(correctAnswers + wrongAnswers, 10)
            finalQuestionCount = customQuestionCount
        }
    }
}

#Preview {
    StudyPlannerView(
        userViewModel: UserViewModel(),
        viewModel: StudyPlanViewModel()
    )
}
