import Foundation
import SwiftUI
import Combine

class AnalyticsViewModel: ObservableObject {
    @Published var subjectPerformance: [SubjectPerformance] = []
    @Published var weeklyStudyTime: [DailyStudyTime] = []
    @Published var recentTestResults: [TestResultWithDetails] = []
    @Published var weakAreas: [WeakArea] = []
    @Published var strengths: [Strength] = []
    @Published var examCountdown: Int = 0 // Days
    @Published var estimatedScore: Double = 0
    @Published var isLoading = false
    @Published var error: String?
    
    // Current filters
    @Published var selectedTimeRange: TimeRange = .month
    @Published var selectedSubjectID: UUID?
    
    private var cancellables = Set<AnyCancellable>()
    
    enum TimeRange: String, CaseIterable {
        case week = "Hafta"
        case month = "Ay"
        case threeMonths = "3 Ay"
        case sixMonths = "6 Ay"
        case year = "Yıl"
    }
    
    struct SubjectPerformance: Identifiable {
        var id = UUID()
        var subject: Subject
        var averageScore: Double
        var testsCompleted: Int
        var masteryLevel: Double
        var trend: Trend
        
        enum Trend {
            case up, down, stable
        }
    }
    
    struct DailyStudyTime: Identifiable {
        var id = UUID()
        var date: Date
        var minutes: Double
        var subjects: [UUID: Double] // SubjectID: minutes
    }
    
    struct TestResultWithDetails: Identifiable {
        var id = UUID()
        var testResult: TestResult
        var subject: Subject
        var topic: Topic?
        var date: Date
    }
    
    struct WeakArea: Identifiable {
        var id = UUID()
        var subject: Subject
        var topic: Topic
        var masteryLevel: Double
        var importance: Int
        var recommendedAction: String
    }
    
    struct Strength: Identifiable {
        var id = UUID()
        var subject: Subject
        var topic: Topic
        var masteryLevel: Double
        var correctStreak: Int
    }
    
    func loadAnalytics(for user: User) {
        isLoading = true
        error = nil
        
        // Simulating a network or storage request
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Calculate countdown
            self.examCountdown = Calendar.current.dateComponents([.day], from: Date(), to: user.examDate).day ?? 0
            
            // Generate subject performance
            var subjectPerf = [SubjectPerformance]()
            for progress in user.studyProgress {
                let averageScore = progress.testScores.isEmpty ? 0 : 
                    progress.testScores.map { $0.score }.reduce(0, +) / Double(progress.testScores.count)
                
                // Determine trend
                let trend: SubjectPerformance.Trend
                if progress.testScores.count >= 2 {
                    let sortedTests = progress.testScores.sorted(by: { $0.date > $1.date })
                    if sortedTests.count >= 2 {
                        let latest = sortedTests[0].score
                        let previous = sortedTests[1].score
                        if latest > previous * 1.05 {
                            trend = .up
                        } else if latest < previous * 0.95 {
                            trend = .down
                        } else {
                            trend = .stable
                        }
                    } else {
                        trend = .stable
                    }
                } else {
                    trend = .stable
                }
                
                subjectPerf.append(SubjectPerformance(
                    subject: progress.subject,
                    averageScore: averageScore,
                    testsCompleted: progress.testScores.count,
                    masteryLevel: progress.masteryLevel,
                    trend: trend
                ))
            }
            
            self.subjectPerformance = subjectPerf
            
            // Generate study time from real test durations (sum by day)
            var weeklyTime = [DailyStudyTime]()
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let dayRange = (0..<30).reversed()
            for dayOffset in dayRange {
                guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
                let dayStart = calendar.startOfDay(for: date)
                guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { continue }
                var subjects = [UUID: Double]()
                var totalMinutes = 0.0
                for progress in user.studyProgress {
                    let testsInDay = progress.testScores.filter { $0.date >= dayStart && $0.date < dayEnd }
                    let subjectMinutes = testsInDay.compactMap { $0.timeTaken }.reduce(0, +) / 60.0
                    if subjectMinutes > 0 {
                        subjects[progress.subject.id] = subjectMinutes
                        totalMinutes += subjectMinutes
                    }
                }
                if totalMinutes > 0 {
                    weeklyTime.append(DailyStudyTime(date: date, minutes: totalMinutes, subjects: subjects))
                }
            }
            self.weeklyStudyTime = weeklyTime
            
            // Generate recent test results
            var testResults = [TestResultWithDetails]()
            for progress in user.studyProgress {
                for testScore in progress.testScores {
                    let topic = progress.subject.topics.first(where: { $0.name == testScore.topicID })
                    testResults.append(TestResultWithDetails(
                        testResult: testScore,
                        subject: progress.subject,
                        topic: topic,
                        date: testScore.date
                    ))
                }
            }
            
            // Sort by date, most recent first
            self.recentTestResults = testResults.sorted { $0.date > $1.date }
            
            // Identify weak areas
            var weakAreas = [WeakArea]()
            for progress in user.studyProgress {
                for topic in progress.subject.topics {
                    let topicCompletion = progress.completedTopics[topic.name] ?? 0.0
                    if topicCompletion < 0.4 && topic.importance >= 3 {
                        weakAreas.append(WeakArea(
                            subject: progress.subject,
                            topic: topic,
                            masteryLevel: topicCompletion,
                            importance: topic.importance,
                            recommendedAction: self.generateRecommendation(
                                topicName: topic.name,
                                masteryLevel: topicCompletion
                            )
                        ))
                    }
                }
            }
            
            // Sort by importance and then by mastery (ascending)
            self.weakAreas = weakAreas.sorted {
                if $0.importance == $1.importance {
                    return $0.masteryLevel < $1.masteryLevel
                }
                return $0.importance > $1.importance
            }
            
            // Identify strengths
            var strengths = [Strength]()
            for progress in user.studyProgress {
                for topic in progress.subject.topics {
                    let topicCompletion = progress.completedTopics[topic.name] ?? 0.0
                    if topicCompletion > 0.7 {
                        strengths.append(Strength(
                            subject: progress.subject,
                            topic: topic,
                            masteryLevel: topicCompletion,
                            correctStreak: max(1, Int((topicCompletion - 0.7) * 50))
                        ))
                    }
                }
            }
            
            // Sort by mastery (descending)
            self.strengths = strengths.sorted { $0.masteryLevel > $1.masteryLevel }
            
            // Calculate estimated score
            if user.examType == .yks {
                // YKS is typically out of 500 points
                let baseScore = 100.0 // Minimum score just for taking the test
                let maxAdditionalPoints = user.targetScore - baseScore
                
                // Calculate weighted average of subject mastery levels
                var totalWeight = 0
                var weightedSum = 0.0
                
                for performance in subjectPerf {
                    // Weight based on topic importance
                    let weight = performance.subject.topics.reduce(0) { $0 + $1.importance }
                    totalWeight += weight
                    weightedSum += performance.masteryLevel * Double(weight)
                }
                
                let averageMastery = totalWeight > 0 ? weightedSum / Double(totalWeight) : 0.0
                
                // Calculate estimated score
                self.estimatedScore = baseScore + maxAdditionalPoints * averageMastery
            } else {
                // LGS is typically out of 500 points with similar logic
                let baseScore = 100.0
                let maxAdditionalPoints = user.targetScore - baseScore
                
                // Calculate using simpler average of subject performance
                let averageMastery = subjectPerf.isEmpty ? 0.0 : 
                    subjectPerf.map { $0.masteryLevel }.reduce(0, +) / Double(subjectPerf.count)
                
                self.estimatedScore = baseScore + maxAdditionalPoints * averageMastery
            }
            
            self.isLoading = false
        }
    }
    
    private func generateRecommendation(topicName: String, masteryLevel: Double) -> String {
        if masteryLevel < 0.2 {
            return "\(topicName) konusuna temel düzeyden başlamalısın. Konu anlatım videoları izle ve temel kavramları öğren."
        } else if masteryLevel < 0.4 {
            return "\(topicName) için daha fazla örnek soru çöz ve eksik olduğun alt konuları tespit et."
        } else {
            return "\(topicName) konusunda zayıf olduğun noktaları belirle ve özet çıkar."
        }
    }
    
    func applyTimeRangeFilter(_ range: TimeRange) {
        selectedTimeRange = range
        
        // In a real app, would re-fetch/filter data based on new time range
    }
}
