import Foundation
import SwiftUI

struct User: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var avatar: String
    var avatarImagePath: String?
    var examType: ExamType
    var targetScore: Double
    var examDate: Date
    var studyProgress: [SubjectProgress]
    var friendIDs: [UUID]
    var achievements: [Achievement]
    var joinDate: Date = Date()
    
    // Study tracking properties
    var dailyStudyGoal: TimeInterval = 10800 // Default 3 hours
    var weeklyStudyGoal: TimeInterval = 75600 // Default 21 hours (3*7)
    var totalStudyTime: TimeInterval = 0 // Total time spent studying
    var currentStudyStreak: Int = 0 // Current consecutive days studied
    var longestStudyStreak: Int = 0 // Longest ever study streak
    var lastStudiedDate: Date? = nil // Last day user studied
    var weeklyQuestionGoal: Int = 350 // Weekly question target
    
    // Premium and trial properties
    var isPremium: Bool = false
    var trialStartDate: Date = Date()
    var trialDaysRemaining: Int {
        let calendar = Calendar.current
        let daysSinceStart = calendar.dateComponents([.day], from: trialStartDate, to: Date()).day ?? 0
        return max(0, 3 - daysSinceStart)
    }
    var isTrialExpired: Bool {
        return trialDaysRemaining <= 0 && !isPremium
    }
    
    // Study sessions for tracking daily progress
    var studySessions: [StudySession] = []
    
    // Today's study time (computed property)
    var todayStudyTime: TimeInterval {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return studySessions
            .filter { calendar.isDate($0.date, inSameDayAs: today) }
            .reduce(0) { $0 + $1.duration }
    }
    
    enum ExamType: String, Codable, CaseIterable {
        case yks = "YKS"
        case lgs = "LGS"
    }
    
    // MARK: - Codable Keys
    enum CodingKeys: String, CodingKey {
        case id, name, avatar, avatarImagePath, examType, targetScore, examDate
        case studyProgress, friendIDs, achievements, joinDate
        case dailyStudyGoal, weeklyStudyGoal, totalStudyTime
        case currentStudyStreak, longestStudyStreak, lastStudiedDate
        case weeklyQuestionGoal, studySessions
        case isPremium, trialStartDate
    }
    
    // MARK: - Computed Properties for Statistics
    
    /// Returns the current week's study time
    var thisWeekStudyTime: TimeInterval {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        return studySessions
            .filter { $0.date >= weekStart }
            .reduce(0) { $0 + $1.duration }
    }
    
    /// Returns the current week's solved questions count
    var thisWeekQuestionCount: Int {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        return studyProgress.flatMap { $0.testScores }
            .filter { $0.date >= weekStart }
            .reduce(0) { $0 + $1.totalQuestions }
    }
    
    /// Returns the current week's accuracy percentage
    var thisWeekAccuracy: Double {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        let weeklyTests = studyProgress.flatMap { $0.testScores }
            .filter { $0.date >= weekStart }
        
        guard !weeklyTests.isEmpty else { return 0.0 }
        
        let totalQuestions = weeklyTests.reduce(0) { $0 + $1.totalQuestions }
        let correctAnswers = weeklyTests.reduce(0) { $0 + $1.correctAnswers }
        
        return totalQuestions > 0 ? Double(correctAnswers) / Double(totalQuestions) * 100.0 : 0.0
    }
    
    /// Returns the previous week's accuracy percentage for comparison
    var lastWeekAccuracy: Double {
        let calendar = Calendar.current
        let now = Date()
        let thisWeekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let lastWeekStart = calendar.date(byAdding: .day, value: -7, to: thisWeekStart) ?? now
        
        let lastWeekTests = studyProgress.flatMap { $0.testScores }
            .filter { $0.date >= lastWeekStart && $0.date < thisWeekStart }
        
        guard !lastWeekTests.isEmpty else { return 0.0 }
        
        let totalQuestions = lastWeekTests.reduce(0) { $0 + $1.totalQuestions }
        let correctAnswers = lastWeekTests.reduce(0) { $0 + $1.correctAnswers }
        
        return totalQuestions > 0 ? Double(correctAnswers) / Double(totalQuestions) * 100.0 : 0.0
    }
}

// MARK: - StudySession Model

struct StudySession: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var duration: TimeInterval // in seconds
    var subjectID: UUID?
    var topicID: String?
    var questionsStudied: Int = 0
    var correctAnswers: Int = 0
    var wrongAnswers: Int = 0
    
    // MARK: - Codable Keys
    enum CodingKeys: String, CodingKey {
        case id, date, duration, subjectID, topicID, questionsStudied, correctAnswers, wrongAnswers
    }
    
    /// Returns formatted duration string (e.g., "1 sa 30 dk")
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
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
}

struct SubjectProgress: Identifiable, Codable, Equatable {
    var id = UUID()
    var subject: Subject
    var completedTopics: [String: Double] // Topic name: Completion percentage
    var testScores: [TestResult]
    var masteryLevel: Double // 0.0 - 1.0
    var lastStudied: Date?
    
    // MARK: - Codable Keys
    enum CodingKeys: String, CodingKey {
        case id, subject, completedTopics, testScores, masteryLevel, lastStudied
    }
    
    var completionPercentage: Double {
        guard !completedTopics.isEmpty else { return 0.0 }
        return completedTopics.values.reduce(0, +) / Double(completedTopics.count)
    }
}

struct TestResult: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var score: Double
    var totalQuestions: Int
    var correctAnswers: Int
    // New optional fields to capture detailed breakdown
    // Kept optional for backward compatibility with previously saved data
    var wrongAnswers: Int?
    var blankAnswers: Int?
    var timeTaken: TimeInterval?
    var topicID: String?
}

struct Achievement: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var description: String
    var iconName: String
    var dateEarned: Date
    var type: AchievementType
    
    enum AchievementType: String, Codable {
        case streak
        case milestone
        case improvement
        case challenge
        case special
    }
}
