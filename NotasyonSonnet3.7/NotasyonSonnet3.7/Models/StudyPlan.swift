import Foundation

struct StudyPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var userID: UUID
    var creationDate: Date = Date()
    var targetExamDate: Date
    var dailyGoals: [DailyGoal]
    var weeklyGoals: [WeeklyGoal]
    var monthlyGoals: [MonthlyGoal]
    
    var remainingDays: Int {
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: Date(), to: targetExamDate).day ?? 0
    }
    
    static func generateAdaptivePlan(
        for user: User,
        examDate: Date,
        subjects: [Subject],
        currentProgress: [SubjectProgress]
    ) -> StudyPlan {
        let calendar = Calendar.current
        let remainingDays = calendar.dateComponents([.day], from: Date(), to: examDate).day ?? 180
        let today = calendar.startOfDay(for: Date())
        
        // Generate daily goals
        var dailyGoals = [DailyGoal]()
        var weeklyGoals = [WeeklyGoal]()
        var monthlyGoals = [MonthlyGoal]()
        
        // Simple algorithm: distribute study sessions based on importance and mastery
        // In a real app, this would be more sophisticated
        for dayOffset in 0..<min(30, remainingDays) {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            
            var sessions = [PlannedStudySession]()
            let subjectsForToday = subjects.sorted { s1, s2 in
                // Get progress for each subject
                let progress1 = currentProgress.first { $0.subject.id == s1.id }?.masteryLevel ?? 0.0
                let progress2 = currentProgress.first { $0.subject.id == s2.id }?.masteryLevel ?? 0.0
                
                // Prioritize subjects with lower mastery and higher importance
                let priority1 = (1.0 - progress1) * Double(s1.topics.reduce(0) { $0 + $1.importance })
                let priority2 = (1.0 - progress2) * Double(s2.topics.reduce(0) { $0 + $1.importance })
                return priority1 > priority2
            }
            
            // Take top 2-3 subjects each day
            for subject in subjectsForToday.prefix(dayOffset % 2 == 0 ? 2 : 3) {
                let progress = currentProgress.first { $0.subject.id == subject.id }
                
                // Find topics to study (apply fixed weights before prioritizing)
                let weightedTopics = subject.topics.map { TopicWeights.merged(from: $0) }
                let topicsToStudy = weightedTopics.sorted { t1, t2 in
                    let completion1 = progress?.completedTopics[t1.name] ?? 0.0
                    let completion2 = progress?.completedTopics[t2.name] ?? 0.0
                    
                    // Priority = (importance × difficulty) ÷ completion
                    let priority1 = Double(t1.importance * t1.difficultyLevel) / (completion1 + 0.1)
                    let priority2 = Double(t2.importance * t2.difficultyLevel) / (completion2 + 0.1)
                    return priority1 > priority2
                }
                
                // Add 1-2 topics per subject
                for topic in topicsToStudy.prefix(Int.random(in: 1...2)) {
                    let duration = min(topic.estimatedStudyTime / 2, 3600.0) // Max 1 hour per session
                    sessions.append(PlannedStudySession(
                        subject: subject,
                        topic: topic,
                        duration: duration,
                        recommendedQuestions: Int.random(in: 5...15)
                    ))
                }
            }
            
            // Add Pomodoro breaks
            var sessionsWithBreaks = [PlannedStudySession]()
            for session in sessions {
                sessionsWithBreaks.append(session)
                if session.duration > 1500 { // If longer than 25 minutes
                    sessionsWithBreaks.append(PlannedStudySession.breakSession(duration: 300)) // 5-minute break
                }
            }
            
            dailyGoals.append(DailyGoal(
                date: date,
                sessions: sessionsWithBreaks,
                recommendedTestID: dayOffset % 7 == 0 ? UUID() : nil // Weekly mock test
            ))
        }
        
        // Generate weekly goals
        let weeksRemaining = remainingDays / 7
        for weekOffset in 0..<min(8, weeksRemaining) {
            guard let weekStartDate = calendar.date(byAdding: .day, value: weekOffset * 7, to: today) else { continue }
            
            let weekSubjects = subjects.sorted { s1, s2 in
                // Prioritize based on exam weight and current progress
                let progress1 = currentProgress.first { $0.subject.id == s1.id }?.masteryLevel ?? 0.0
                let progress2 = currentProgress.first { $0.subject.id == s2.id }?.masteryLevel ?? 0.0
                return (1.0 - progress1) > (1.0 - progress2)
            }
            
            // Create focus areas and completion targets
            var focusAreas = [(subject: Subject, target: Double)]()
            for subject in weekSubjects.prefix(3) {
                let currentMastery = currentProgress.first { $0.subject.id == subject.id }?.masteryLevel ?? 0.0
                let targetIncrease = min(0.2, 1.0 - currentMastery) // Aim for 20% improvement
                focusAreas.append((subject, currentMastery + targetIncrease))
            }
            
            weeklyGoals.append(WeeklyGoal(
                weekStartDate: weekStartDate,
                focusSubjects: focusAreas.map { $0.subject },
                completionTargets: Dictionary(uniqueKeysWithValues: focusAreas.map { ($0.subject.id.uuidString, $0.target) }),
                recommendedTestCount: min(3, weekOffset + 1)
            ))
        }
        
        // Generate monthly goals
        let monthsRemaining = remainingDays / 30
        for monthOffset in 0..<min(3, monthsRemaining) {
            guard let monthStartDate = calendar.date(byAdding: .month, value: monthOffset, to: today) else { continue }
            
            // Set broader goals for the month
            let targetMasteryIncrease = 0.25 // Aim for 25% improvement each month
            var masteryTargets = [String: Double]()
            
            for subject in subjects {
                let currentMastery = currentProgress.first { $0.subject.id == subject.id }?.masteryLevel ?? 0.0
                let target = min(1.0, currentMastery + targetMasteryIncrease)
                masteryTargets[subject.id.uuidString] = target
            }
            
            monthlyGoals.append(MonthlyGoal(
                monthStartDate: monthStartDate,
                subjectMasteryTargets: masteryTargets,
                recommendedFullMockExams: monthOffset + 1
            ))
        }
        
        return StudyPlan(
            userID: user.id,
            targetExamDate: examDate,
            dailyGoals: dailyGoals,
            weeklyGoals: weeklyGoals,
            monthlyGoals: monthlyGoals
        )
    }
}

struct DailyGoal: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var sessions: [PlannedStudySession]
    var recommendedTestID: UUID?
    var isCompleted = false
    
    var totalStudyTime: TimeInterval {
        sessions.reduce(0) { $0 + $1.duration }
    }
}

struct WeeklyGoal: Identifiable, Codable, Equatable {
    var id = UUID()
    var weekStartDate: Date
    var focusSubjects: [Subject]
    var completionTargets: [String: Double] // SubjectID: Target completion percentage
    var recommendedTestCount: Int
    var completedTestCount: Int = 0
    
    var weekEndDate: Date {
        Calendar.current.date(byAdding: .day, value: 6, to: weekStartDate) ?? weekStartDate
    }
}

struct MonthlyGoal: Identifiable, Codable, Equatable {
    var id = UUID()
    var monthStartDate: Date
    var subjectMasteryTargets: [String: Double] // SubjectID: Target mastery level
    var recommendedFullMockExams: Int
    var completedMockExams: Int = 0
    
    var monthEndDate: Date {
        Calendar.current.date(byAdding: .month, value: 1, to: monthStartDate) ?? monthStartDate
    }
}

struct PlannedStudySession: Identifiable, Codable, Equatable {
    var id = UUID()
    var subject: Subject?
    var topic: Topic?
    var duration: TimeInterval // In seconds
    var startTime: Date?
    var endTime: Date?
    var isCompleted = false
    var isBreak = false
    var recommendedQuestions: Int = 0
    var completedQuestions: Int = 0
    var correctAnswers: Int = 0
    var wrongAnswers: Int = 0
    
    var progress: Double {
        guard let start = startTime, let end = endTime else { return 0.0 }
        let elapsed = end.timeIntervalSince(start)
        return min(1.0, elapsed / duration)
    }
    
    static func breakSession(duration: TimeInterval = 300) -> PlannedStudySession {
        PlannedStudySession(
            duration: duration,
            isBreak: true
        )
    }
}
