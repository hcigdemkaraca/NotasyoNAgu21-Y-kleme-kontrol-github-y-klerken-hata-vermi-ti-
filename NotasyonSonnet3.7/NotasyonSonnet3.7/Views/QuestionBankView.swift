import SwiftUI

struct QuestionBankView: View {
    @ObservedObject var userViewModel: UserViewModel
    @ObservedObject var viewModel: QuestionBankViewModel
    
    @State private var showingFilters = false
    @State private var showingQuizSetup = false
    @State private var showingQuestionDetail = false
    @State private var selectedQuestion: Question?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Content based on state
                if viewModel.isLoading {
                    loadingView
                } else if viewModel.isQuizActive {
                    quizView
                } else {
                    VStack(spacing: 0) {
                        // Filter bar
                        filterBar
                        
                        // Question content
                        questionListView
                    }
                }
            }
            .navigationTitle("Soru Bankası")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showingFilters = true
                    }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(NotasyonColors.primary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingQuizSetup = true
                    }) {
                        Text("Quiz")
                            .font(.notasyonCallout.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(NotasyonColors.primary)
                            .cornerRadius(12)
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                FilterView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingQuizSetup) {
                QuizSetupView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingQuestionDetail) {
                if let question = selectedQuestion {
                    QuestionDetailView(question: question, viewModel: viewModel)
                }
            }
            .onAppear {
                if let user = userViewModel.currentUser {
                    viewModel.loadQuestions(for: user)
                }
            }
        .onChange(of: userViewModel.currentUser?.examType, initial: false) { _, _ in
            if let user = userViewModel.currentUser {
                viewModel.loadQuestions(for: user)
            }
        }
        }
    }
    
    // MARK: - Filter Bar
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // Subject filter
                if let _ = userViewModel.currentUser {
                    // ViewModel'in aktif ders listesini kullan (ID ve isimler garantili)
                    ForEach(viewModel.activeSubjects) { subject in
                        FilterChip(
                            title: subject.name,
                            isSelected: viewModel.selectedSubjectID == subject.id,
                            color: Color(subject.color)
                        ) {
                            if viewModel.selectedSubjectID == subject.id {
                                viewModel.selectedSubjectID = nil
                            } else {
                                viewModel.selectedSubjectID = subject.id
                            }
                            viewModel.applyFilters()
                        }
                    }
                }
                
                // Difficulty filter
                FilterChip(
                    title: "Zorluk: \(viewModel.difficultyRange.lowerBound)-\(viewModel.difficultyRange.upperBound)",
                    isSelected: viewModel.difficultyRange != 1...5,
                    color: NotasyonColors.secondary
                ) {
                    showingFilters = true
                }
                
                // Bookmarked filter
                FilterChip(
                    title: "Favoriler",
                    isSelected: viewModel.showBookmarkedOnly,
                    color: NotasyonColors.warning
                ) {
                    viewModel.showBookmarkedOnly.toggle()
                    viewModel.applyFilters()
                }
                
                // Incorrect only filter
                FilterChip(
                    title: "Yanlışlar",
                    isSelected: viewModel.showIncorrectOnly,
                    color: NotasyonColors.error
                ) {
                    viewModel.showIncorrectOnly.toggle()
                    viewModel.applyFilters()
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background(NotasyonColors.background)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: NotasyonColors.primary))
                .scaleEffect(1.5)
            
            Text("Sorular yükleniyor...")
                .font(.notasyonBody)
                .foregroundColor(NotasyonColors.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Question List View
    private var questionListView: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Stats header
                HStack {
                    Text("\(viewModel.filteredQuestions.count) soru")
                        .font(.notasyonSubheadline)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    Spacer()
                    
                    if !viewModel.filteredQuestions.isEmpty,
                       let current = viewModel.currentQuestion,
                       let index = viewModel.filteredQuestions.firstIndex(where: { $0.id == current.id }) {
                        Text("\(index + 1) / \(viewModel.filteredQuestions.count)")
                            .font(.notasyonSubheadline)
                            .foregroundColor(NotasyonColors.secondaryText)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                if viewModel.filteredQuestions.isEmpty {
                    emptyStateView
                } else if let currentQuestion = viewModel.currentQuestion {
                    // Question card view
                    questionCard(currentQuestion)
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        .id(currentQuestion.id)
                    
                    // Navigation controls
                    navigationControls
                        .padding(.horizontal)
                } else {
                    // Show first question if currentQuestion is nil
                    Text("Sorular yükleniyor...")
                        .font(.notasyonBody)
                        .foregroundColor(NotasyonColors.secondaryText)
                        .padding()
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(NotasyonColors.secondaryText)
            
            Text("Soru bulunamadı")
                .font(.notasyonTitle3)
                .foregroundColor(NotasyonColors.text)
            
            Text("Filtreleri değiştirerek daha fazla soru bulabilirsin")
                .font(.notasyonBody)
                .foregroundColor(NotasyonColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Button(action: {
                // Reset filters
                viewModel.selectedSubjectID = nil
                viewModel.selectedTopicID = nil
                viewModel.difficultyRange = 1...5
                viewModel.showBookmarkedOnly = false
                viewModel.showIncorrectOnly = false
                viewModel.applyFilters()
            }) {
                Text("Filtreleri Temizle")
                    .font(.notasyonCallout.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(NotasyonColors.primary)
                    .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    // MARK: - Question Card
    private func questionCard(_ question: Question) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Question header
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    if let subject = userViewModel.currentUser?.studyProgress.first(where: { $0.subject.id == question.subjectID })?.subject {
                        Text(subject.name)
                            .font(.notasyonCaption.weight(.medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(Color(subject.color))
                            .cornerRadius(12)
                    }
                    
                    HStack {
                        // Difficulty indicator (bars), stars yerine kalite çağrışımı yapmayan görsel
                        difficultyIndicator(level: question.difficultyLevel)
                        
                        Spacer()
                        
                        // Bookmark button
                        Button(action: {
                            viewModel.toggleBookmark(for: question)
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }) {
                            Image(systemName: question.isBookmarked ? "bookmark.fill" : "bookmark")
                                .font(.notasyonTitle3)
                                .foregroundColor(question.isBookmarked ? NotasyonColors.warning : NotasyonColors.secondaryText)
                        }
                    }
                }
            }
            
            // Question text
            Text(question.text)
                .font(.notasyonBody)
                .foregroundColor(NotasyonColors.text)
                .lineSpacing(4)
                .padding(.vertical, 8)
            
            // Answer options
            VStack(spacing: 12) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    answerOption(
                        option: option,
                        index: index,
                        question: question,
                        isSelected: question.userAnswerIndex == index
                    )
                }
            }
            
            // Question stats - yalnızca bu oturumda işaretlendiyse göster
            if question.userAnswerIndex != nil {
                questionStats(question)
            }
            
            // Action buttons
            HStack(spacing: 12) {
                Button(action: {
                    selectedQuestion = question
                    showingQuestionDetail = true
                }) {
                    Text("Detay")
                        .font(.notasyonCallout)
                        .foregroundColor(NotasyonColors.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(NotasyonColors.primary.opacity(0.1))
                        .cornerRadius(12)
                }
                
                if !question.notes.isEmpty {
                    Button(action: {
                        selectedQuestion = question
                        showingQuestionDetail = true
                    }) {
                        Text("Not Görüntüle")
                            .font(.notasyonCallout)
                            .foregroundColor(NotasyonColors.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(NotasyonColors.secondary.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    private func answerOption(option: String, index: Int, question: Question, isSelected: Bool) -> some View {
        Button(action: {
            let isCorrect = viewModel.answerQuestion(question, with: index)
            
            // Haptic feedback based on correctness
            if isCorrect {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            }
        }) {
            HStack(alignment: .top, spacing: 12) {
                // Option letter
                Text(String(Character(UnicodeScalar(65 + index)!)))
                    .font(.notasyonCallout.weight(.semibold))
                    .foregroundColor(
                        question.userAnswerIndex == nil ? NotasyonColors.primary :
                            index == question.correctAnswerIndex ? .white :
                            isSelected ? .white : NotasyonColors.primary
                    )
                    .frame(width: 24, height: 24)
                    .background(
                        Circle().fill(
                            question.userAnswerIndex == nil ? NotasyonColors.primary.opacity(0.1) :
                                index == question.correctAnswerIndex ? NotasyonColors.success :
                                isSelected ? NotasyonColors.error : NotasyonColors.primary.opacity(0.1)
                        )
                    )
                
                // Option text
                Text(option)
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.text)
                    .multilineTextAlignment(.leading)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // Result indicator
                if question.userAnswerIndex != nil {
                    if index == question.correctAnswerIndex {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(NotasyonColors.success)
                    } else if isSelected {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(NotasyonColors.error)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        question.userAnswerIndex == nil ? NotasyonColors.primary.opacity(0.2) :
                            index == question.correctAnswerIndex ? NotasyonColors.success :
                            isSelected ? NotasyonColors.error : NotasyonColors.primary.opacity(0.2),
                        lineWidth: 2
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                question.userAnswerIndex == nil ? Color.clear :
                                    index == question.correctAnswerIndex ? NotasyonColors.success.opacity(0.1) :
                                    isSelected ? NotasyonColors.error.opacity(0.1) : Color.clear
                            )
                    )
            )
        }
        .disabled(question.userAnswerIndex != nil)
        .buttonStyle(PlainButtonStyle())
    }
    
    private func questionStats(_ question: Question) -> some View {
        HStack(spacing: 20) {
            statItem(
                label: "Deneme",
                value: "\(question.attemptCount)",
                color: NotasyonColors.primary
            )
            
            statItem(
                label: "Doğru",
                value: "\(question.correctAttempts)",
                color: NotasyonColors.success
            )
            
            statItem(
                label: "Başarı",
                value: "%\(Int(question.masteryLevel * 100))",
                color: question.masteryLevel > 0.7 ? NotasyonColors.success : 
                      question.masteryLevel > 0.4 ? NotasyonColors.warning : NotasyonColors.error
            )
        }
        .padding()
        .background(NotasyonColors.background)
        .cornerRadius(12)
    }
    
    private func statItem(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.notasyonCaption)
                .foregroundColor(NotasyonColors.tertiaryText)
            
            Text(value)
                .font(.notasyonSubheadline.bold())
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Navigation Controls
    private var navigationControls: some View {
        HStack(spacing: 16) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    viewModel.previousQuestion()
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .medium))
                    Text("Önceki")
                        .font(.notasyonCallout.weight(.medium))
                }
                .foregroundColor(viewModel.currentQuestionIndex > 0 ? NotasyonColors.primary : NotasyonColors.tertiaryText)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(viewModel.currentQuestionIndex > 0 ? NotasyonColors.primary.opacity(0.1) : NotasyonColors.tertiaryText.opacity(0.1))
                )
            }
            .disabled(viewModel.currentQuestionIndex <= 0 || viewModel.filteredQuestions.isEmpty)
            
            Spacer()
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    viewModel.nextQuestion()
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }) {
                HStack(spacing: 8) {
                    Text("Sonraki")
                        .font(.notasyonCallout.weight(.medium))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(viewModel.currentQuestionIndex < viewModel.filteredQuestions.count - 1 ? NotasyonColors.primary : NotasyonColors.tertiaryText)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(viewModel.currentQuestionIndex < viewModel.filteredQuestions.count - 1 ? NotasyonColors.primary.opacity(0.1) : NotasyonColors.tertiaryText.opacity(0.1))
                )
            }
            .disabled(viewModel.currentQuestionIndex >= viewModel.filteredQuestions.count - 1 || viewModel.filteredQuestions.isEmpty)
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Quiz View
    private var quizView: some View {
        VStack(spacing: 20) {
            // Quiz header
            HStack {
                Text("Quiz")
                    .font(.notasyonTitle2)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                Button("Bitir") {
                    viewModel.endQuiz()
                }
                .foregroundColor(NotasyonColors.error)
            }
            .padding(.horizontal)
            
            // Timer if active
            if viewModel.quizTimeRemaining > 0 {
                Text(formatQuizTime(viewModel.quizTimeRemaining))
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(viewModel.quizTimeRemaining < 300 ? NotasyonColors.error : NotasyonColors.primary)
                    .padding(.horizontal)
            }
            
            // Progress
            if !viewModel.quizQuestions.isEmpty {
                ProgressView(value: Double(viewModel.currentQuestionIndex + 1), total: Double(viewModel.quizQuestions.count))
                    .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.primary))
                    .padding(.horizontal)
                
                Text("Soru \(viewModel.currentQuestionIndex + 1) / \(viewModel.quizQuestions.count)")
                    .font(.notasyonSubheadline)
                    .foregroundColor(NotasyonColors.secondaryText)
            }
            
            // Current question
            if let currentQuestion = viewModel.currentQuestion,
               viewModel.currentQuestionIndex < viewModel.quizQuestions.count {
                quizQuestionCard(currentQuestion)
                    .padding(.horizontal)
            }
            
            Spacer()
        }
    }
    
    private func quizQuestionCard(_ question: Question) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(question.text)
                .font(.notasyonBody)
                .foregroundColor(NotasyonColors.text)
                .lineSpacing(4)
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
            
            VStack(spacing: 12) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    Button(action: {
                        viewModel.answerQuizQuestion(index)
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }) {
                        HStack(alignment: .top, spacing: 12) {
                            Text(String(Character(UnicodeScalar(65 + index)!)))
                                .font(.notasyonCallout.weight(.semibold))
                                .foregroundColor(NotasyonColors.primary)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(NotasyonColors.primary.opacity(0.1)))
                            
                            Text(option)
                                .font(.notasyonBody)
                                .foregroundColor(NotasyonColors.text)
                                .multilineTextAlignment(.leading)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(NotasyonColors.primary.opacity(0.2), lineWidth: 2)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Helper Methods
    private func formatTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return "\(minutes):\(secs < 10 ? "0" : "")\(secs)"
    }
    
    private func formatQuizTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}

// MARK: - Supporting Views

extension QuestionBankView {
    // Zorluk seviyesini yıldız yerine 5 dikey çubukla gösteren kompakt gösterge
    @ViewBuilder
    fileprivate func difficultyIndicator(level: Int) -> some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 2)
                    .fill(idx <= level ? NotasyonColors.warning : NotasyonColors.tertiaryText.opacity(0.4))
                    .frame(width: 6, height: CGFloat(8 + idx * 4))
            }
        }
        .accessibilityLabel(Text("Zorluk seviyesi \(level) / 5"))
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.notasyonCallout)
                .foregroundColor(isSelected ? .white : color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? color : color.opacity(0.1))
                )
        }
    }
}

struct FilterView: View {
    @ObservedObject var viewModel: QuestionBankViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Zorluk Seviyesi") {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Zorluk: \(viewModel.difficultyRange.lowerBound) - \(viewModel.difficultyRange.upperBound)")
                            .font(.notasyonSubheadline)
                            .foregroundColor(NotasyonColors.text)
                        
                        // Custom range slider would go here
                        // For now, we'll use a simple picker approach
                        HStack {
                            Text("Min:")
                            Picker("", selection: Binding(
                                get: { viewModel.difficultyRange.lowerBound },
                                set: { newValue in
                                    viewModel.difficultyRange = newValue...max(newValue, viewModel.difficultyRange.upperBound)
                                }
                            )) {
                                ForEach(1...5, id: \.self) { level in
                                    Text("\(level)").tag(level)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                        
                        HStack {
                            Text("Max:")
                            Picker("", selection: Binding(
                                get: { viewModel.difficultyRange.upperBound },
                                set: { newValue in
                                    viewModel.difficultyRange = min(newValue, viewModel.difficultyRange.lowerBound)...newValue
                                }
                            )) {
                                ForEach(1...5, id: \.self) { level in
                                    Text("\(level)").tag(level)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                    }
                }
                
                Section("Filtreler") {
                    Toggle("Sadece Favoriler", isOn: $viewModel.showBookmarkedOnly)
                    Toggle("Sadece Yanlış Yapılanlar", isOn: $viewModel.showIncorrectOnly)
                }
            }
            .navigationTitle("Filtreler")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Uygula") {
                        viewModel.applyFilters()
                        dismiss()
                    }
                }
            }
        }
    }
}

struct QuizSetupView: View {
    @ObservedObject var viewModel: QuestionBankViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var questionCount = 10
    @State private var timeLimit: Double = 600 // 10 minutes
    @State private var hasTimeLimit = true
    @State private var selectedSubjectID: UUID?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Quiz Ayarları") {
                    Stepper("Soru Sayısı: \(questionCount)", value: $questionCount, in: 5...50, step: 5)
                    
                    Toggle("Süre Sınırı", isOn: $hasTimeLimit)
                    
                    if hasTimeLimit {
                        VStack(alignment: .leading) {
                            Text("Süre: \(Int(timeLimit / 60)) dakika")
                            Slider(value: $timeLimit, in: 300...3600, step: 300)
                        }
                    }
                }
                
                Section("Konu Seçimi") {
                    Picker("Ders", selection: $selectedSubjectID) {
                        Text("Tüm Dersler").tag(nil as UUID?)
                        // Add subjects here - would need access to user data
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section {
                    Button(action: {
                        viewModel.startQuiz(
                            subjectID: selectedSubjectID,
                            topicID: nil,
                            questionCount: questionCount,
                            timeLimit: hasTimeLimit ? timeLimit : nil
                        )
                        dismiss()
                    }) {
                        Text("Quiz Başlat")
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
            .navigationTitle("Quiz Kurulumu")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct QuestionDetailView: View {
    let question: Question
    @ObservedObject var viewModel: QuestionBankViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var noteText: String
    
    init(question: Question, viewModel: QuestionBankViewModel) {
        self.question = question
        self.viewModel = viewModel
        self._noteText = State(initialValue: question.notes)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Question text
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Soru")
                            .font(.notasyonHeadline)
                            .foregroundColor(NotasyonColors.text)
                        
                        Text(question.text)
                            .font(.notasyonBody)
                            .foregroundColor(NotasyonColors.text)
                            .lineSpacing(4)
                    }
                    .padding()
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(16)
                    
                    // Question info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Soru Bilgileri")
                            .font(.notasyonHeadline)
                            .foregroundColor(NotasyonColors.text)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Zorluk Seviyesi: \(question.difficultyLevel)/5")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                
                                Text("Deneme Sayısı: \(question.attemptCount)")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                
                                if question.userAnswerIndex != nil {
                                    Text("Son Cevabınız: \(String(Character(UnicodeScalar(65 + question.userAnswerIndex!)!)))")
                                        .font(.notasyonCaption)
                                        .foregroundColor(question.isCorrect == true ? NotasyonColors.success : NotasyonColors.error)
                                }
                            }
                            
                            Spacer()
                            
                            if question.isBookmarked {
                                Image(systemName: "bookmark.fill")
                                    .foregroundColor(NotasyonColors.primary)
                                    .font(.title2)
                            }
                        }
                    }
                    .padding()
                    .background(NotasyonColors.secondaryBackground.opacity(0.5))
                    .cornerRadius(16)
                    
                    // Correct answer
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Doğru Cevap")
                            .font(.notasyonHeadline)
                            .foregroundColor(NotasyonColors.success)
                        
                        Text(question.options[question.correctAnswerIndex])
                            .font(.notasyonBody)
                            .foregroundColor(NotasyonColors.text)
                    }
                    .padding()
                    .background(NotasyonColors.success.opacity(0.1))
                    .cornerRadius(16)
                    
                    // Explanation
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Açıklama")
                            .font(.notasyonHeadline)
                            .foregroundColor(NotasyonColors.text)
                        
                        if !question.explanation.isEmpty {
                            Text(question.explanation)
                                .font(.notasyonBody)
                                .foregroundColor(NotasyonColors.text)
                                .lineSpacing(4)
                        } else {
                            Text("Bu soru için henüz açıklama bulunmamaktadır.")
                                .font(.notasyonBody)
                                .foregroundColor(NotasyonColors.tertiaryText)
                                .italic()
                        }
                    }
                    .padding()
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(16)
                    
                    // Notes section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Notlarım")
                            .font(.notasyonHeadline)
                            .foregroundColor(NotasyonColors.text)
                        
                        TextEditor(text: $noteText)
                            .font(.notasyonBody)
                            .frame(minHeight: 100)
                            .padding(8)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        
                        Button(action: {
                            viewModel.saveNote(noteText, for: question)
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                        }) {
                            Text("Notu Kaydet")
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
                .padding()
            }
            .navigationTitle("Soru Detayı")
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

#Preview {
    QuestionBankView(
        userViewModel: UserViewModel(),
        viewModel: QuestionBankViewModel()
    )
}
