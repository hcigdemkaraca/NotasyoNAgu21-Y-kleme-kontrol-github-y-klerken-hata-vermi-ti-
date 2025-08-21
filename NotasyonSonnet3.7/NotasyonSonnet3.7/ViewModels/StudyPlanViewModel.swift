import Foundation
import SwiftUI
import Combine
import ActivityKit
import UserNotifications

class StudyPlanViewModel: ObservableObject {
    @Published var studyPlan: StudyPlan?
    @Published var todayGoal: DailyGoal?
    @Published var currentSession: PlannedStudySession?
    @Published var isSessionActive = false
    @Published var elapsedTime: TimeInterval = 0
    @Published var isLoading = false
    @Published var error: String?
    
    // Reference to UserViewModel for statistics updates
    weak var userViewModel: UserViewModel?
    
    // Pomodoro timer properties
    @Published var isPomodoroActive = false
    @Published var pomodoroMinutes = 25
    @Published var pomodoroSeconds = 0
    @Published var pomodoroRounds = 0
    
    // Weekly and monthly progress
    @Published var weeklyCompletion: [String: Double] = [:] // SubjectID: completion percentage
    @Published var monthlyMastery: [String: Double] = [:] // SubjectID: mastery level
    
    private var cancellables = Set<AnyCancellable>()
    private var timer: Timer?
    private var pomodoroTimer: Timer?
    private var sessionTimer: Timer?
    
    // Live Activity tracking
    @Published var currentLiveActivity: Activity<StudyActivityAttributes>?
    private var liveActivityTimer: Timer?
    private var lastUpdatePercentage: Double = 0.0
    
    init() {
        setupNotificationObservers()
    }
    
    private func setupNotificationObservers() {
        // Listen for stop session notification from widget
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleStopSessionFromWidget),
            name: NSNotification.Name("StopStudySessionFromWidget"),
            object: nil
        )
    }
    
    @objc private func handleStopSessionFromWidget() {
        DispatchQueue.main.async {
            print("🎯 DEBUG: Stop session requested from widget")
            if self.isSessionActive {
                self.completeStudySession()
                print("✅ DEBUG: Session stopped from widget successfully")
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        sessionTimer?.invalidate()
        liveActivityTimer?.invalidate()
    }
    
    func loadStudyPlan(for user: User) {
        isLoading = true
        error = nil
        
        // Simulating a network or storage request
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Generate a new study plan
            let subjects = user.examType == .yks ? 
                Subject.sampleYKSSubjects : Subject.sampleLGSSubjects
            
            self.studyPlan = StudyPlan.generateAdaptivePlan(
                for: user,
                examDate: user.examDate,
                subjects: subjects,
                currentProgress: user.studyProgress
            )
            
            // Get today's goal
            let today = Calendar.current.startOfDay(for: Date())
            self.todayGoal = self.studyPlan?.dailyGoals.first { 
                Calendar.current.isDate($0.date, inSameDayAs: today)
            }
            
            // Prepare weekly and monthly stats
            if let weeklyGoal = self.studyPlan?.weeklyGoals.first {
                for subject in weeklyGoal.focusSubjects {
                    let progress = user.studyProgress.first { $0.subject.id == subject.id }?.completionPercentage ?? 0.0
                    self.weeklyCompletion[subject.id.uuidString] = progress
                }
            }
            
            if let monthlyGoal = self.studyPlan?.monthlyGoals.first {
                for (subjectID, _) in monthlyGoal.subjectMasteryTargets {
                    let subject = subjects.first { $0.id.uuidString == subjectID }
                    let progress = user.studyProgress.first { $0.subject.id == subject?.id }?.masteryLevel ?? 0.0
                    self.monthlyMastery[subjectID] = progress
                }
            }
            
            self.isLoading = false
        }
    }
    
    func addBreakSession(duration: Int) {
        guard var goal = todayGoal else { return }
        
        let breakSession = PlannedStudySession(
            id: UUID(),
            subject: nil,
            topic: nil,
            duration: TimeInterval(duration * 60), // Convert minutes to seconds
            startTime: Date(),
            endTime: Date().addingTimeInterval(TimeInterval(duration * 60)),
            isCompleted: false,
            isBreak: true,
            recommendedQuestions: 0,
            completedQuestions: 0,
            correctAnswers: 0,
            wrongAnswers: 0
        )
        
        goal.sessions.append(breakSession)
        
        // Update today's goal in study plan
        if var plan = studyPlan {
            if let goalIndex = plan.dailyGoals.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: Date()) }) {
                plan.dailyGoals[goalIndex] = goal
                studyPlan = plan
                todayGoal = goal
                
                print("✅ DEBUG: Break session added successfully - Duration: \(duration) minutes")
            }
        }
    }
    
    func startStudySession(_ session: PlannedStudySession) {
        var updatedSession = session
        updatedSession.startTime = Date()
        
        currentSession = updatedSession
        isSessionActive = true
        elapsedTime = 0
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedTime += 1
        }
        
        // Update the session in the study plan
        updateSessionInPlan(updatedSession)
    }
    
    func completeStudySessionWithQuestions(correctAnswers: Int, wrongAnswers: Int, totalQuestions: Int) {
        print("🎯 DEBUG: completeStudySessionWithQuestions() called")
        print("📊 Questions: \(totalQuestions) total, \(correctAnswers) correct, \(wrongAnswers) wrong")
        
        guard let session = currentSession else { 
            print("❌ DEBUG: No current session in completeStudySessionWithQuestions()")
            return 
        }
        
        // Update session with question data
        var updatedSession = session
        updatedSession.completedQuestions = totalQuestions
        updatedSession.correctAnswers = correctAnswers
        updatedSession.wrongAnswers = wrongAnswers
        
        // Replace current session with updated one before ending
        currentSession = updatedSession
        
        // End the session (this will create StudySession and update statistics)
        endSession()
        
        // Update the session in study plan
        updatedSession.isCompleted = true
        updatedSession.endTime = Date()
        
        if var updatedGoal = todayGoal {
            if let index = updatedGoal.sessions.firstIndex(where: { $0.id == session.id }) {
                updatedGoal.sessions[index] = updatedSession
                todayGoal = updatedGoal
            }
        }
        
        print("✅ DEBUG: Session completed with questions successfully")
    }
    
    func completeStudySession() {
        print("🎯 DEBUG: completeStudySession() called")
        guard let session = currentSession else { 
            print("❌ DEBUG: No current session in completeStudySession()")
            return 
        }
        
        print("✅ DEBUG: Completing session: \(session.subject?.name ?? "Unknown")")
        
        // CRITICAL: End the session first to update statistics
        endSession()
        
        // Update the session
        var updatedSession = session
        updatedSession.isCompleted = true
        updatedSession.endTime = Date()
        
        // Update the study plan
        if var updatedGoal = todayGoal {
            if let index = updatedGoal.sessions.firstIndex(where: { $0.id == session.id }) {
                updatedGoal.sessions[index] = updatedSession
                
                // Check if all sessions are completed
                updatedGoal.isCompleted = updatedGoal.sessions.allSatisfy { $0.isCompleted || $0.isBreak }
                
                // Update the study plan
                if var plan = studyPlan,
                   let goalIndex = plan.dailyGoals.firstIndex(where: { $0.id == updatedGoal.id }) {
                    plan.dailyGoals[goalIndex] = updatedGoal
                    studyPlan = plan
                    todayGoal = updatedGoal
                }
            }
        }
        
        stopSession()
    }
    
    func skipStudySession() {
        guard let session = currentSession else { return }
        
        // Skip the session without marking as completed
        if var updatedGoal = todayGoal {
            if let index = updatedGoal.sessions.firstIndex(where: { $0.id == session.id }) {
                // Just remove it from today's sessions
                updatedGoal.sessions.remove(at: index)
                
                // Update the study plan
                if var plan = studyPlan,
                   let goalIndex = plan.dailyGoals.firstIndex(where: { $0.id == updatedGoal.id }) {
                    plan.dailyGoals[goalIndex] = updatedGoal
                    studyPlan = plan
                    todayGoal = updatedGoal
                }
            }
        }
        
        stopSession()
    }
    
    func stopSession() {
        timer?.invalidate()
        timer = nil
        currentSession = nil
        isSessionActive = false
        elapsedTime = 0
    }
    
    func startPomodoro() {
        isPomodoroActive = true
        
        pomodoroTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.pomodoroSeconds > 0 {
                self.pomodoroSeconds -= 1
            } else if self.pomodoroMinutes > 0 {
                self.pomodoroMinutes -= 1
                self.pomodoroSeconds = 59
            } else {
                self.pomodoroRounds += 1
                
                // Play sound and vibrate
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                
                // If it's a break round, set 5 minutes, otherwise 25 minutes
                if self.pomodoroRounds % 2 == 0 {
                    self.pomodoroMinutes = 25
                } else {
                    self.pomodoroMinutes = 5
                }
                
                self.pomodoroSeconds = 0
            }
        }
    }
    
    func stopPomodoro() {
        isPomodoroActive = false
        pomodoroTimer?.invalidate()
        pomodoroTimer = nil
        pomodoroMinutes = 25
        pomodoroSeconds = 0
    }
    
    func resetPomodoro() {
        pomodoroMinutes = 25
        pomodoroSeconds = 0
        pomodoroRounds = 0
    }
    
    private func updateSessionInPlan(_ updatedSession: PlannedStudySession) {
        guard var plan = studyPlan else { return }
        
        // Find and update the session in daily goals
        for goalIndex in plan.dailyGoals.indices {
            if let sessionIndex = plan.dailyGoals[goalIndex].sessions.firstIndex(where: { $0.id == updatedSession.id }) {
                plan.dailyGoals[goalIndex].sessions[sessionIndex] = updatedSession
                studyPlan = plan
                
                // Update today's goal if it's the current date
                if Calendar.current.isDate(plan.dailyGoals[goalIndex].date, inSameDayAs: Date()) {
                    todayGoal = plan.dailyGoals[goalIndex]
                }
                break
            }
        }
    }

    // Konu değişimi gibi dışarıdan güncellemeler için public sarmalayıcı
    func updateSessionInPlanExternal(_ updatedSession: PlannedStudySession) {
        updateSessionInPlan(updatedSession)
        // Eğer güncellediğimiz oturum şu an başlatılmışsa referansı da güncelle
        if let current = currentSession, current.id == updatedSession.id {
            currentSession = updatedSession
        }
    }
    
    func deleteSession(_ session: PlannedStudySession) {
        // Remove the session from the daily goals
        guard var plan = studyPlan else { return }
        
        for (dayIndex, dailyGoal) in plan.dailyGoals.enumerated() {
            if let sessionIndex = dailyGoal.sessions.firstIndex(where: { $0.id == session.id }) {
                plan.dailyGoals[dayIndex].sessions.remove(at: sessionIndex)
                studyPlan = plan
                
                // Also update today's goal if it matches
                if Calendar.current.isDate(dailyGoal.date, inSameDayAs: Date()) {
                    todayGoal = plan.dailyGoals[dayIndex]
                }
                
                // If the deleted session was the current session, clear it
                if let current = currentSession, current.id == session.id {
                    currentSession = nil
                    isSessionActive = false
                }
                return
            }
        }
    }
    
    // MARK: - Study Session Management
    
    func startSession(_ session: PlannedStudySession) {
        currentSession = session
        isSessionActive = true
        elapsedTime = 0
        
        // Start timer
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedTime += 1
        }
        
        // Start Live Activity
        if #available(iOS 16.1, *) {
            startLiveActivity(for: session)
        }
        
        print("Started study session: \(session.subject?.name ?? "Unknown Subject") - \(session.topic?.name ?? "General")")
    }
    
    func pauseSession() {
        isSessionActive = false
        sessionTimer?.invalidate()
        sessionTimer = nil
        
        // Update Live Activity to paused state
        if #available(iOS 16.1, *) {
            updateLiveActivity(isActive: false, currentBreak: false)
        }
        
        print("Paused study session")
    }
    
    func resumeSession() {
        guard currentSession != nil else { return }
        isSessionActive = true
        
        // Restart timer
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedTime += 1
        }
        
        // Update Live Activity to active state
        if #available(iOS 16.1, *) {
            updateLiveActivity(isActive: true, currentBreak: false)
        }
        
        print("Resumed study session")
    }
    
    func endSession() {
        print("🔴 DEBUG: endSession() called")
        print("🔴 DEBUG: elapsedTime = \(elapsedTime) seconds")
        
        sessionTimer?.invalidate()
        sessionTimer = nil
        
        // End Live Activity
        if #available(iOS 16.1, *) {
            endLiveActivity()
        }
        
        guard let session = currentSession else {
            print("❌ DEBUG: No currentSession - aborting endSession()")
            isSessionActive = false
            currentSession = nil
            elapsedTime = 0
            return
        }
        
        print("✅ DEBUG: currentSession exists: \(session.subject?.name ?? "Unknown Subject")")
        
        let sessionDuration = elapsedTime
        print("🔴 DEBUG: sessionDuration = \(sessionDuration) seconds")
        
        // Create study session record
        let studySession = StudySession(
            date: Date(),
            duration: sessionDuration,
            subjectID: session.subject?.id,
            topicID: session.topic?.id.uuidString,
            questionsStudied: session.completedQuestions
        )
        
        print("✅ DEBUG: StudySession created with duration: \(studySession.duration)")
        
        // Update user statistics immediately
        print("🔧 DEBUG: About to call updateUserStatistics...")
        updateUserStatistics(with: studySession, session: session)
        
        // Update session in study plan
        updateSessionInPlan(session)
        
        isSessionActive = false
        currentSession = nil
        elapsedTime = 0
        
        print("🎉 ✅ Study session completed - Duration: \(sessionDuration) seconds")
        print("📊 Statistics should be updated immediately")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    }
    
    private func updateUserStatistics(with studySession: StudySession, session: PlannedStudySession) {
        print("🔧 DEBUG: updateUserStatistics called")
        print("🔧 DEBUG: studySession.duration = \(studySession.duration) seconds")
        
        guard let userViewModel = userViewModel else {
            print("❌ CRITICAL: UserViewModel reference is missing - cannot update statistics")
            print("🔧 DEBUG: userViewModel = nil")
            return
        }
        
        print("✅ DEBUG: UserViewModel reference exists")
        print("📊 Updating user statistics immediately...")
        
        // Update user data directly
        guard var user = userViewModel.currentUser else {
            print("❌ CRITICAL: No current user found")
            print("🔧 DEBUG: userViewModel.currentUser = nil")
            return
        }
        
        print("✅ DEBUG: Current user found: \(user.name)")
        print("🔧 DEBUG: User before update - Total study time: \(user.totalStudyTime) seconds")
        print("🔧 DEBUG: User before update - Study sessions count: \(user.studySessions.count)")
        print("🔧 DEBUG: User before update - thisWeekStudyTime: \(user.thisWeekStudyTime) seconds")
        
        // Add study session to user's record
        user.studySessions.append(studySession)
        print("✅ DEBUG: Study session added to user.studySessions")
        
        // Update total study time
        let oldTotalTime = user.totalStudyTime
        user.totalStudyTime += studySession.duration
        print("✅ DEBUG: Total study time updated from \(oldTotalTime) to \(user.totalStudyTime) seconds")
        
        // Update study streak
        updateStudyStreakForUser(&user)
        print("✅ DEBUG: Study streak updated")
        
        // Update subject progress if available
        if let subject = session.subject {
            updateSubjectProgressForUser(&user, subjectId: subject.id, timeStudied: studySession.duration)
            print("✅ DEBUG: Subject progress updated for \(subject.name)")
        }
        
        print("🔧 DEBUG: User after update - Total study time: \(user.totalStudyTime) seconds")
        print("🔧 DEBUG: User after update - Study sessions count: \(user.studySessions.count)")
        print("🔧 DEBUG: User after update - thisWeekStudyTime: \(user.thisWeekStudyTime) seconds")
        
        // Save updated user data
        userViewModel.updateUser(user)
        print("✅ DEBUG: userViewModel.updateUser() called")
        
        // Force UI update by posting notification to main thread
        DispatchQueue.main.async {
            // This ensures ProfileView gets updated immediately
            userViewModel.objectWillChange.send()
            print("✅ DEBUG: UI refresh forced via objectWillChange.send()")
        }
        
        print("🎉 ✅ Statistics updated successfully!")
        print("📈 Subject: \(session.subject?.name ?? "Unknown")")
        print("⏰ Duration: \(Int(studySession.duration)) seconds")
        print("📊 Total study time updated: \(user.totalStudyTime) seconds")
        print("📊 Weekly study time: \(user.thisWeekStudyTime) seconds")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    }
    
    // Helper functions for updating user statistics
    private func updateStudyStreakForUser(_ user: inout User) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // Check if user studied today
        let studiedToday = user.studySessions.contains { calendar.isDate($0.date, inSameDayAs: today) }
        let studiedYesterday = user.studySessions.contains { calendar.isDate($0.date, inSameDayAs: yesterday) }
        
        if studiedToday {
            if let lastDate = user.lastStudiedDate, calendar.isDate(lastDate, inSameDayAs: yesterday) {
                // Continuing streak
                user.currentStudyStreak += 1
            } else if user.lastStudiedDate == nil || !calendar.isDate(user.lastStudiedDate!, inSameDayAs: today) {
                // Starting new streak or first study of today
                user.currentStudyStreak = max(1, user.currentStudyStreak)
            }
            
            user.lastStudiedDate = Date()
            user.longestStudyStreak = max(user.longestStudyStreak, user.currentStudyStreak)
        }
    }
    
    private func updateSubjectProgressForUser(_ user: inout User, subjectId: UUID, timeStudied: TimeInterval) {
        // Find and update subject progress
        if let index = user.studyProgress.firstIndex(where: { $0.subject.id == subjectId }) {
            // Update mastery level based on time spent (simple calculation)
            let masteryGain = min(timeStudied / 3600 * 0.1, 0.05) // Max 5% per session
            user.studyProgress[index].masteryLevel = min(1.0, user.studyProgress[index].masteryLevel + masteryGain)
            user.studyProgress[index].lastStudied = Date()
        }
    }
    
    // MARK: - Live Activity Methods
    
    @available(iOS 16.1, *)
    private func startLiveActivity(for session: PlannedStudySession) {
        print("🔄 Attempting to start Live Activity...")
        
        // Request permission if not granted
        Task {
            let authorizationInfo = ActivityAuthorizationInfo()
            print("📱 Live Activities enabled: \(authorizationInfo.areActivitiesEnabled)")
            print("📱 Activity authorization: OK")
            
            guard authorizationInfo.areActivitiesEnabled else {
                print("❌ Live Activities not enabled by user")
                return
            }
            
            await MainActor.run {
                self.startLiveActivityInternal(for: session)
            }
        }
    }
    
    @available(iOS 16.1, *)
    private func startLiveActivityInternal(for session: PlannedStudySession) {
        guard let subject = session.subject else {
            print("❌ Cannot start Live Activity: No subject found")
            return
        }
        
        print("✅ Starting Live Activity for: \(subject.name)")
        
        let attributes = StudyActivityAttributes(
            subjectName: subject.name,
            subjectColor: getSubjectColorHex(subject),
            sessionType: getSessionType(session),
            startTime: Date(),
            plannedDuration: session.duration,
            userName: "Öğrenci"
        )
        
        let contentState = StudyActivityAttributes.ContentState(
            studyDuration: 0,
            currentTime: Date(),
            isActive: true,
            currentBreak: false,
            targetDuration: session.duration,
            completionPercentage: 0.0
        )
        
                    do {
                let activity = try Activity<StudyActivityAttributes>.request(
                    attributes: attributes,
                    contentState: contentState,
                    pushType: nil
                )
                
                currentLiveActivity = activity
                
                // Start Live Activity update timer (update every 10 seconds instead of 2)
                liveActivityTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
                    self?.updateLiveActivityContent()
                }
                
                print("🎉 ✅ LIVE ACTIVITY STARTED SUCCESSFULLY! 🎉")
                print("📱 Activity ID: \(activity.id)")
                print("📱 Activity State: \(activity.activityState)")
                print("📱 Subject: \(subject.name)")
                print("📱 Duration: \(session.duration) seconds")
                
                // Show alert for debugging
                DispatchQueue.main.async {
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = windowScene.windows.first,
                       let rootViewController = window.rootViewController {
                        
                        let alert = UIAlertController(title: "Canlı Aktivite Başlatıldı! 🎉", 
                                                    message: "Kilit ekranınızı veya Dynamic Island'ı kontrol edin", 
                                                    preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "Tamam", style: .default))
                        rootViewController.present(alert, animated: true)
                    }
                }
                
            } catch {
                print("❌ ⚠️ LIVE ACTIVITY FAILED TO START: \(error)")
                print("📱 Error details: \(error.localizedDescription)")
                
                // Show error alert
                DispatchQueue.main.async {
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = windowScene.windows.first,
                       let rootViewController = window.rootViewController {
                        
                        let alert = UIAlertController(title: "Live Activity Error ❌", 
                                                    message: error.localizedDescription, 
                                                    preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default))
                        rootViewController.present(alert, animated: true)
                    }
                }
            }
    }
    
    @available(iOS 16.1, *)
    private func updateLiveActivity(isActive: Bool, currentBreak: Bool) {
        guard let activity = currentLiveActivity,
              activity.activityState == .active else { return }
        
        updateLiveActivityContent(forceActive: isActive, forceBreak: currentBreak)
    }
    
    @available(iOS 16.1, *)
    private func updateLiveActivityContent(forceActive: Bool? = nil, forceBreak: Bool? = nil) {
        guard let activity = currentLiveActivity,
              activity.activityState == .active,
              let session = currentSession else { return }
        
        let completionPercentage = session.duration > 0 ? min(elapsedTime / session.duration, 1.0) : 0.0
        
        // Only update if there's meaningful change (avoid spam updates)
        let percentageDifference = abs(completionPercentage - lastUpdatePercentage)
        
        // Only update if percentage changed by at least 2% or forced update
        guard percentageDifference >= 0.02 || forceActive != nil || forceBreak != nil else {
            return
        }
        
        lastUpdatePercentage = completionPercentage
        
        let updatedContentState = StudyActivityAttributes.ContentState(
            studyDuration: elapsedTime,
            currentTime: Date(),
            isActive: forceActive ?? isSessionActive,
            currentBreak: forceBreak ?? false,
            targetDuration: session.duration,
            completionPercentage: completionPercentage
        )
        
        Task {
            await activity.update(using: updatedContentState)
            print("📱 Live Activity updated - Progress: \(Int(completionPercentage * 100))%")
        }
    }
    
    @available(iOS 16.1, *)
    private func endLiveActivity() {
        liveActivityTimer?.invalidate()
        liveActivityTimer = nil
        lastUpdatePercentage = 0.0
        
        guard let activity = currentLiveActivity else { return }
        
        let finalState = StudyActivityAttributes.ContentState(
            studyDuration: elapsedTime,
            currentTime: Date(),
            isActive: false,
            currentBreak: false,
            targetDuration: currentSession?.duration ?? 0,
            completionPercentage: 1.0
        )
        
        Task {
            await activity.end(using: finalState, dismissalPolicy: .default)
        }
        
        currentLiveActivity = nil
        print("✅ Live Activity ended")
    }
    
    // Helper methods
    private func getSubjectColorHex(_ subject: Subject) -> String {
        switch subject.name.lowercased() {
        case "matematik", "math":
            return "007AFF"
        case "fizik", "physics":
            return "FF9500"
        case "kimya", "chemistry":
            return "34C759"
        case "biyoloji", "biology":
            return "32D74B"
        case "edebiyat", "literature":
            return "AF52DE"
        case "tarih", "history":
            return "FF2D92"
        case "coğrafya", "geography":
            return "5856D6"
        case "felsefe", "philosophy":
            return "FF6B35"
        case "ingilizce", "english":
            return "007AFF"
        default:
            return "007AFF"
        }
    }
    
    private func getSessionType(_ session: PlannedStudySession) -> String {
        if session.duration <= 1500 {
            return StudySessionType.pomodoro.rawValue
        } else {
            return StudySessionType.lesson.rawValue
        }
    }
}
