import Foundation
import SwiftUI
import Combine

class UserViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var error: String?
    
    // For onboarding
    @Published var newUserName = ""
    @Published var selectedExamType: User.ExamType = .yks
    @Published var targetScore: Double = 450.0
    @Published var examDate = Date().addingTimeInterval(86400 * 180) // 180 days from now
    
    // Data stores
    private var cancellables = Set<AnyCancellable>()
    private let watchService = WatchConnectivityService.shared
    
    init() {
        loadCurrentUser()
    }
    
    func loadCurrentUser() {
        isLoading = true
        error = nil
        
        // Cihaz depolamasından (UserDefaults) kullanıcıyı yükle
        DispatchQueue.main.async {
            let defaults = UserDefaults.standard
            if let data = defaults.data(forKey: Self.storageKey),
               let user = try? JSONDecoder().decode(User.self, from: data) {
                self.currentUser = user
            } else {
                self.currentUser = nil // Onboarding'den başlayacak
            }
            self.isLoading = false
        }
    }
    
    func createNewUser() -> User? {
        guard !newUserName.isEmpty else {
            error = "İsim boş olamaz"
            return nil
        }
        
        let newUser = User(
            name: newUserName,
            avatar: "person.crop.circle.fill", // Default avatar
            examType: selectedExamType,
            targetScore: targetScore,
            examDate: examDate,
            studyProgress: [],
            friendIDs: [],
            achievements: [
                Achievement(
                    title: "Başlangıç",
                    description: "NotasyoN'a hoş geldin!",
                    iconName: "star.fill",
                    dateEarned: Date(),
                    type: .special
                )
            ]
        )
        
        // Initialize subjects based on exam type
        let progress = self.buildDefaultProgress(for: selectedExamType)
        
        currentUser = newUser
        currentUser?.studyProgress = progress
        
        // Initialize user with clean stats
        initializeNewUserStats()
        
        saveCurrentUser()
        
        // Setup watch notifications for new user
        if let user = currentUser {
            watchService.scheduleWatchReminders(for: user)
            watchService.sendStudyDataToWatch(user)
        }
        
        return currentUser
    }
    func buildDefaultProgress(for examType: User.ExamType) -> [SubjectProgress] {
        let subjects = examType == .yks ? Subject.sampleYKSSubjects : Subject.sampleLGSSubjects
        var progress = [SubjectProgress]()
        for subject in subjects {
            var completedTopics = [String: Double]()
            for topic in subject.topics { completedTopics[topic.name] = 0.0 }
            progress.append(SubjectProgress(
                subject: subject,
                completedTopics: completedTopics,
                testScores: [],
                masteryLevel: 0.0,
                lastStudied: nil
            ))
        }
        return progress
    }

    
    func updateUser(_ user: User) {
        currentUser = user
        saveCurrentUser()
        
        // Sync data to Apple Watch
        watchService.sendStudyDataToWatch(user)
    }
    
    func logout() {
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: Self.storageKey)
    }

    // MARK: - Persistence
    private static let storageKey = "notasyon_current_user"
    private func saveCurrentUser() {
        guard let user = currentUser else { return }
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    // MARK: - App Reset
    func resetApp() {
        print("🔄 Resetting app and clearing all data")
        
        // Kullanıcıyı ve uygulama ayarlarını temizle
        if let path = currentUser?.avatarImagePath {
            try? FileManager.default.removeItem(atPath: path)
        }
        currentUser = nil
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: Self.storageKey)
        // Bildirim ayarları anahtarlarını da temizle
        defaults.removeObject(forKey: "notifications_enabled")
        defaults.removeObject(forKey: "study_reminders")
        defaults.removeObject(forKey: "achievement_alerts")
        defaults.removeObject(forKey: "weekly_reports")
        
        print("✅ App reset completed")
    }
    
    /// Reset current user's statistics while keeping the user
    func resetUserStatistics() {
        guard var user = currentUser else { return }
        
        print("🔄 Resetting user statistics to zero")
        
        // Reset all study-related statistics
        user.studySessions = []
        user.totalStudyTime = 0
        user.currentStudyStreak = 0
        user.longestStudyStreak = 0
        user.lastStudiedDate = nil
        
        // Clear all test scores and progress
        for i in 0..<user.studyProgress.count {
            user.studyProgress[i].testScores = []
            user.studyProgress[i].masteryLevel = 0.0
            user.studyProgress[i].lastStudied = nil
            
            // Reset all topic progress to 0
            for (topicName, _) in user.studyProgress[i].completedTopics {
                user.studyProgress[i].completedTopics[topicName] = 0.0
            }
        }
        
        print("✅ User statistics reset: thisWeekStudyTime=\(user.thisWeekStudyTime), thisWeekQuestionCount=\(user.thisWeekQuestionCount)")
        
        updateUser(user)
    }

    // MARK: - Test Results
    func addTestResult(subjectID: UUID, topicID: String?, totalQuestions: Int, correctAnswers: Int, wrongAnswers: Int? = nil, blankAnswers: Int? = nil, date: Date = Date(), timeTaken: TimeInterval? = nil) {
        guard var user = currentUser else { return }
        guard let idx = user.studyProgress.firstIndex(where: { $0.subject.id == subjectID }) else { return }
        let providedWrong = wrongAnswers ?? max(totalQuestions - correctAnswers - (blankAnswers ?? 0), 0)
        let providedBlank = blankAnswers ?? max(totalQuestions - correctAnswers - providedWrong, 0)
        let scorePercent = totalQuestions > 0 ? Double(correctAnswers) / Double(totalQuestions) * 100.0 : 0.0
        let newResult = TestResult(
            date: date,
            score: scorePercent,
            totalQuestions: totalQuestions,
            correctAnswers: correctAnswers,
            wrongAnswers: providedWrong,
            blankAnswers: providedBlank,
            timeTaken: timeTaken,
            topicID: topicID
        )
        user.studyProgress[idx].testScores.append(newResult)

        // Recalculate topic mastery based on the average score of tests for that topic
        if let topicID = topicID {
            let topicTests = user.studyProgress[idx].testScores.filter { $0.topicID == topicID }
            if !topicTests.isEmpty {
                let averagePercent = topicTests.map { $0.score }.reduce(0, +) / Double(topicTests.count)
                // Store mastery as 0...1
                user.studyProgress[idx].completedTopics[topicID] = averagePercent / 100.0
            }
        }

        // Update subject mastery as average of topic completions
        let completions = Array(user.studyProgress[idx].completedTopics.values)
        if !completions.isEmpty {
            user.studyProgress[idx].masteryLevel = completions.reduce(0, +) / Double(completions.count)
        }
        
        // Update last studied date for this subject
        user.studyProgress[idx].lastStudied = date
        
        // Add study session if timeTaken is provided
        if let timeTaken = timeTaken, timeTaken > 0 {
            let studySession = StudySession(
                date: date,
                duration: timeTaken,
                subjectID: subjectID,
                topicID: topicID,
                questionsStudied: totalQuestions
            )
            user.studySessions.append(studySession)
            user.totalStudyTime += timeTaken
            
            // Update study streak
            updateStudyStreak(&user)
        }

        updateUser(user)
    }
    
    // MARK: - Study Session Management
    
    /// Adds a new study session and updates streak
    func addStudySession(duration: TimeInterval, subjectID: UUID? = nil, topicID: String? = nil, questionsStudied: Int = 0) {
        guard var user = currentUser else { return }
        
        let newSession = StudySession(
            date: Date(),
            duration: duration,
            subjectID: subjectID,
            topicID: topicID,
            questionsStudied: questionsStudied
        )
        
        user.studySessions.append(newSession)
        user.totalStudyTime += duration
        
        updateStudyStreak(&user)
        updateUser(user)
    }
    
    /// Updates study streak based on study sessions
    private func updateStudyStreak(_ user: inout User) {
        let calendar = Calendar.current
        let today = Date()
        
        // Check if user studied today
        let hasStudiedToday = user.studySessions.contains { session in
            calendar.isDate(session.date, inSameDayAs: today)
        }
        
        if hasStudiedToday {
            // If last studied date is yesterday, continue streak
            if let lastStudied = user.lastStudiedDate,
               calendar.isDate(lastStudied, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: today) ?? today) {
                user.currentStudyStreak += 1
            } else if let lastStudied = user.lastStudiedDate,
                     calendar.isDate(lastStudied, inSameDayAs: today) {
                // Already studied today, don't increment
            } else {
                // First time studying or gap in streak
                user.currentStudyStreak = 1
            }
            
            user.lastStudiedDate = today
            
            // Update longest streak if needed
            if user.currentStudyStreak > user.longestStudyStreak {
                user.longestStudyStreak = user.currentStudyStreak
                
                // Send achievement notification to watch
                let achievement = Achievement(
                    title: "Yeni Rekor!",
                    description: "\(user.longestStudyStreak) günlük çalışma serisinde yeni rekor!",
                    iconName: "flame.fill",
                    dateEarned: Date(),
                    type: .streak
                )
                watchService.sendAchievementToWatch(title: achievement.title, description: achievement.description)
            }
            
            // Check for milestone achievements
            if user.currentStudyStreak == 7 {
                watchService.sendAchievementToWatch(title: "1 Hafta Serisi! 🔥", description: "7 gün boyunca düzenli çalıştın!")
            } else if user.currentStudyStreak == 30 {
                watchService.sendAchievementToWatch(title: "1 Ay Serisi! 🏆", description: "30 gün boyunca düzenli çalıştın! Muhteşem!")
            } else if user.currentStudyStreak == 100 {
                watchService.sendAchievementToWatch(title: "100 Gün Serisi! 👑", description: "İnanılmaz disiplin! 100 gün çalışma serisi!")
            }
        }
    }
    
    /// Checks and resets streak if user hasn't studied
    func checkAndUpdateStreakDaily() {
        guard var user = currentUser else { return }
        
        let calendar = Calendar.current
        let today = Date()
        
        // If last studied date is not yesterday or today, reset streak
        if let lastStudied = user.lastStudiedDate {
            let daysBetween = calendar.dateComponents([.day], from: lastStudied, to: today).day ?? 0
            if daysBetween > 1 {
                user.currentStudyStreak = 0
            }
        }
        
        updateUser(user)
    }
    
    // MARK: - Statistics Helpers
    
    /// Returns formatted study time string
    func formatStudyTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 && minutes > 0 {
            return "\(hours) sa \(minutes) dk"
        } else if hours > 0 {
            return "\(hours) sa"
        } else if minutes > 0 {
            return "\(minutes) dk"
        } else {
            return "0 dk"
        }
    }
    
    /// Returns accuracy change text
    func getAccuracyChangeText() -> String {
        guard let user = currentUser else { return "" }
        
        let thisWeek = user.thisWeekAccuracy
        let lastWeek = user.lastWeekAccuracy
        
        if lastWeek == 0 {
            return "İlk hafta"
        }
        
        let change = thisWeek - lastWeek
        if change > 0 {
            return "+\(Int(change))% bu hafta"
        } else if change < 0 {
            return "\(Int(change))% bu hafta"
        } else {
            return "Aynı seviyede"
        }
    }
    
    /// Returns accuracy change color
    func getAccuracyChangeColor() -> Color {
        guard let user = currentUser else { return NotasyonColors.secondaryText }
        
        let thisWeek = user.thisWeekAccuracy
        let lastWeek = user.lastWeekAccuracy
        
        let change = thisWeek - lastWeek
        if change > 0 {
            return NotasyonColors.success
        } else if change < 0 {
            return NotasyonColors.error
        } else {
            return NotasyonColors.secondaryText
        }
    }
    
    /// Initialize user with clean slate - no sample data
    private func initializeNewUserStats() {
        guard var user = currentUser else { return }
        
        print("🔄 Initializing new user with clean stats")
        
        // Ensure all stats start at 0
        user.studySessions = []
        user.totalStudyTime = 0
        user.currentStudyStreak = 0
        user.longestStudyStreak = 0
        user.lastStudiedDate = nil
        
        // Clear any existing test scores and reset progress to start fresh
        for i in 0..<user.studyProgress.count {
            user.studyProgress[i].testScores = []
            user.studyProgress[i].masteryLevel = 0.0
            user.studyProgress[i].lastStudied = nil
            
            // Also reset completed topics to 0
            for (topicName, _) in user.studyProgress[i].completedTopics {
                user.studyProgress[i].completedTopics[topicName] = 0.0
            }
        }
        
        print("✅ User stats initialized: Sessions=\(user.studySessions.count), TotalTime=\(user.totalStudyTime), Streak=\(user.currentStudyStreak)")
        print("✅ Subject progress: \(user.studyProgress.map { "\($0.subject.name): \($0.testScores.count) tests" })")
        
        updateUser(user)
    }
}
