import Foundation
import SwiftUI
import Combine

class QuestionBankViewModel: ObservableObject {
    @Published var questions: [Question] = []
    @Published var filteredQuestions: [Question] = []
    @Published var activeSubjects: [Subject] = []
    @Published var currentQuestion: Question?
    @Published var currentQuestionIndex: Int = 0
    @Published var isLoading = false
    @Published var error: String?
    
    // Filters
    @Published var selectedSubjectID: UUID?
    @Published var selectedTopicID: UUID?
    @Published var difficultyRange: ClosedRange<Int> = 1...5
    @Published var showBookmarkedOnly = false
    @Published var showIncorrectOnly = false
    
    // Quiz mode
    @Published var isQuizActive = false
    @Published var quizQuestions: [Question] = []
    @Published var quizTimeRemaining: TimeInterval = 0
    @Published var quizScore: Int = 0
    
    private var cancellables = Set<AnyCancellable>()
    private var quizTimer: Timer?

    // Fallback generator to guarantee unique questions without repeating text
    private func generateFallbackQuestion(subject: Subject, topic: Topic, uniqueSuffix: Int = 0) -> Question {
        let optionA = Int.random(in: 10...50)
        let optionB = optionA * 2
        let options = ["A) \(optionA)", "B) \(optionB)", "C) \(optionA + 1)", "D) \(optionB + 4)", "E) \(optionA - 3)"]
        let text = "\(subject.name) - \(topic.name): Basit bir hesaplama sorusu, doğru cevap hangisi? (\(uniqueSuffix))"
        let correct = 1
        return Question(
            id: UUID(),
            text: text,
            options: options,
            correctAnswerIndex: correct,
            explanation: "İki katı olan seçenek doğrudur.",
            topicID: topic.id,
            subjectID: subject.id,
            difficultyLevel: max(1, min(5, topic.difficultyLevel)),
            tags: [subject.name, "Generated"]
        )
    }
    
    func loadQuestions(for user: User) {
        isLoading = true
        error = nil
        var allQuestions: [Question] = []
        let canonicalSubjects = (user.examType == .lgs) ? Subject.sampleLGSSubjects : Subject.sampleYKSSubjects
        let targetPerSubject = 20
        for subject in canonicalSubjects {
            var subjectQuestions: [Question] = []
            var seenTexts = Set<String>()
            for topic in subject.topics {
                let generated = Question.generateMockQuestions(
                    forTopic: topic.id,
                    subjectID: subject.id,
                    subjectName: subject.name,
                    examType: user.examType
                )
                for q in generated where !seenTexts.contains(q.text) {
                    seenTexts.insert(q.text)
                    subjectQuestions.append(q)
                }
            }
            let topics = subject.topics.shuffled()
            var topicIndex = 0
            var safetyCounter = 0
            let maxAttempts = 100 // Sonsuz döngüyü önlemek için
            
            while subjectQuestions.count < targetPerSubject, !topics.isEmpty, safetyCounter < maxAttempts {
                safetyCounter += 1
                let nextTopic = topics[topicIndex % topics.count]
                topicIndex += 1
                let generated = Question.generateMockQuestions(
                    forTopic: nextTopic.id,
                    subjectID: subject.id,
                    subjectName: subject.name,
                    examType: user.examType
                )
                var addedAny = false
                for q in generated where !seenTexts.contains(q.text) {
                    seenTexts.insert(q.text)
                    subjectQuestions.append(q)
                    addedAny = true
                    if subjectQuestions.count >= targetPerSubject { break }
                }
                if !addedAny {
                    // Benzersiz metin garantisi için rastgele sayı ekle
                    let uniqueSuffix = Int.random(in: 1000...9999)
                    let fallback = self.generateFallbackQuestion(subject: subject, topic: nextTopic, uniqueSuffix: uniqueSuffix)
                    if !seenTexts.contains(fallback.text) {
                        seenTexts.insert(fallback.text)
                        subjectQuestions.append(fallback)
                    }
                }
            }
            let capped = Array(subjectQuestions.prefix(targetPerSubject))
            allQuestions.append(contentsOf: capped)
        }
        allQuestions = allQuestions.map { q in
            var question = q
            if Double.random(in: 0...1) < 0.7 {
                question.attemptCount = Int.random(in: 1...5)
                question.correctAttempts = Int.random(in: 0...question.attemptCount)
                question.lastAttemptDate = Date().addingTimeInterval(-Double.random(in: 0...30) * 86400)
                question.timeSpent = Double.random(in: 30...300)
            }
            if Double.random(in: 0...1) < 0.2 { question.isBookmarked = true }
            if Double.random(in: 0...1) < 0.3 { question.notes = "Bu soruyu çözerken dikkat etmem gereken noktalar..." }
            return question
        }
        self.activeSubjects = canonicalSubjects
        self.questions = allQuestions
        self.selectedSubjectID = nil
        self.selectedTopicID = nil
        self.applyFilters()
        if !self.filteredQuestions.isEmpty {
            self.currentQuestion = self.filteredQuestions.first
            self.currentQuestionIndex = 0
        }
        self.isLoading = false
    }
    
    func applyFilters() {
        filteredQuestions = questions.filter { question in
            // Subject filter
            if let subjectID = selectedSubjectID, question.subjectID != subjectID {
                return false
            }
            
            // Topic filter
            if let topicID = selectedTopicID, question.topicID != topicID {
                return false
            }
            
            // Difficulty filter
            if !difficultyRange.contains(question.difficultyLevel) {
                return false
            }
            
            // Bookmarked filter
            if showBookmarkedOnly && !question.isBookmarked {
                return false
            }
            
            // Incorrect answers filter
            if showIncorrectOnly {
                if question.isCorrect != false { // Must be explicitly false, not nil or true
                    return false
                }
            }
            
            return true
        }
        
        // Filtrelenmiş sorular boşsa ve hiçbir filtre aktif değilse tüm soruları göster
        if filteredQuestions.isEmpty && selectedSubjectID == nil && selectedTopicID == nil && !showBookmarkedOnly && !showIncorrectOnly {
            filteredQuestions = questions
        }
        
        // Mevcut soruyu güncelle
        if !filteredQuestions.isEmpty {
            if currentQuestion == nil || !filteredQuestions.contains(where: { $0.id == currentQuestion?.id }) {
                currentQuestion = filteredQuestions.first
                currentQuestionIndex = 0
            } else if let current = currentQuestion,
                      let index = filteredQuestions.firstIndex(where: { $0.id == current.id }) {
                currentQuestionIndex = index
            }
        } else {
            currentQuestion = nil
            currentQuestionIndex = 0
        }
    }
    
    func nextQuestion() {
        guard !filteredQuestions.isEmpty else { return }
        
        currentQuestionIndex = (currentQuestionIndex + 1) % filteredQuestions.count
        currentQuestion = filteredQuestions[currentQuestionIndex]
    }
    
    func previousQuestion() {
        guard !filteredQuestions.isEmpty else { return }
        
        currentQuestionIndex = (currentQuestionIndex - 1 + filteredQuestions.count) % filteredQuestions.count
        currentQuestion = filteredQuestions[currentQuestionIndex]
    }
    
    func answerQuestion(_ question: Question, with answerIndex: Int) -> Bool {
        guard let index = questions.firstIndex(where: { $0.id == question.id }) else { return false }
        
        var updatedQuestion = question
        updatedQuestion.userAnswerIndex = answerIndex
        updatedQuestion.attemptCount += 1
        updatedQuestion.lastAttemptDate = Date()
        
        if answerIndex == question.correctAnswerIndex {
            updatedQuestion.correctAttempts += 1
            questions[index] = updatedQuestion
            
            if let filteredIndex = filteredQuestions.firstIndex(where: { $0.id == question.id }) {
                filteredQuestions[filteredIndex] = updatedQuestion
            }
            
            if currentQuestion?.id == question.id {
                currentQuestion = updatedQuestion
            }
            
            return true
        } else {
            questions[index] = updatedQuestion
            
            if let filteredIndex = filteredQuestions.firstIndex(where: { $0.id == question.id }) {
                filteredQuestions[filteredIndex] = updatedQuestion
            }
            
            if currentQuestion?.id == question.id {
                currentQuestion = updatedQuestion
            }
            
            return false
        }
    }
    
    func toggleBookmark(for question: Question) {
        guard let index = questions.firstIndex(where: { $0.id == question.id }) else { return }
        
        var updatedQuestion = question
        updatedQuestion.isBookmarked.toggle()
        questions[index] = updatedQuestion
        
        if let filteredIndex = filteredQuestions.firstIndex(where: { $0.id == question.id }) {
            filteredQuestions[filteredIndex] = updatedQuestion
        }
        
        if currentQuestion?.id == question.id {
            currentQuestion = updatedQuestion
        }
    }
    
    func saveNote(_ note: String, for question: Question) {
        guard let index = questions.firstIndex(where: { $0.id == question.id }) else { return }
        
        var updatedQuestion = question
        updatedQuestion.notes = note
        questions[index] = updatedQuestion
        
        if let filteredIndex = filteredQuestions.firstIndex(where: { $0.id == question.id }) {
            filteredQuestions[filteredIndex] = updatedQuestion
        }
        
        if currentQuestion?.id == question.id {
            currentQuestion = updatedQuestion
        }
    }
    
    // QUIZ FUNCTIONS
    
    func startQuiz(subjectID: UUID?, topicID: UUID?, questionCount: Int, timeLimit: TimeInterval?) {
        // Ensure unique questions by text
        var seen = Set<String>()
        var quizPool: [Question] = []
        for q in questions {
            if !seen.contains(q.text) {
                seen.insert(q.text)
                quizPool.append(q)
            }
        }
        
        // Apply subject filter if needed
        if let subjectID = subjectID {
            quizPool = quizPool.filter { $0.subjectID == subjectID }
        }
        
        // Apply topic filter if needed
        if let topicID = topicID {
            quizPool = quizPool.filter { $0.topicID == topicID }
        }
        
        // Ensure we have enough questions
        guard quizPool.count >= questionCount else {
            error = "Not enough questions available for this quiz"
            return
        }
        
        // Select random questions ve quiz için kullanıcı cevaplarını sıfırla
        quizQuestions = Array(quizPool.shuffled().prefix(questionCount)).map { q in
            var cleaned = q
            cleaned.userAnswerIndex = nil
            return cleaned
        }
        currentQuestion = quizQuestions.first
        currentQuestionIndex = 0
        quizScore = 0
        isQuizActive = true
        
        // Start timer if needed
        if let timeLimit = timeLimit {
            quizTimeRemaining = timeLimit
            quizTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                if self.quizTimeRemaining > 0 {
                    self.quizTimeRemaining -= 1
                } else {
                    self.endQuiz()
                }
            }
        }
    }
    
    func answerQuizQuestion(_ answerIndex: Int) {
        guard isQuizActive, currentQuestionIndex < quizQuestions.count else { return }
        
        let currentId = quizQuestions[currentQuestionIndex].id
        let isCorrect = answerQuestion(quizQuestions[currentQuestionIndex], with: answerIndex)
        // Merkez sorusu güncellendikten sonra quizQuestions içindeki kopyayı da güncelle
        if let updated = questions.first(where: { $0.id == currentId }),
           currentQuestionIndex < quizQuestions.count {
            quizQuestions[currentQuestionIndex] = updated
        }
        if isCorrect {
            quizScore += 1
        }
        
        // Move to next question or end quiz
        if currentQuestionIndex < quizQuestions.count - 1 {
            currentQuestionIndex += 1
            currentQuestion = quizQuestions[currentQuestionIndex]
        } else {
            endQuiz()
        }
    }
    
    func endQuiz() {
        isQuizActive = false
        quizTimer?.invalidate()
        quizTimer = nil
        
        // In a real app, would save quiz results to user history
    }
}
