import SwiftUI
import Charts

struct AnalyticsView: View {
    @ObservedObject var userViewModel: UserViewModel
    @ObservedObject var viewModel: AnalyticsViewModel
    
    @State private var selectedSubjectID: UUID?
    @State private var showingDetailView = false
    @State private var detailViewType: DetailViewType = .weakAreas
    @State private var showingAddTestResult = false
    
    enum DetailViewType {
        case weakAreas
        case strengths
        case testResults
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Score prediction card
                    scorePredictionCard
                    
                    // Subject performance charts
                    subjectPerformanceCard
                    
                    // Study time tracking
                    studyTimeTrackingCard
                    
                    // Weak areas and strengths
                    HStack(spacing: 12) {
                        // Weak areas
                        weakAreasCard
                        
                        // Strengths
                        strengthsCard
                    }
                    
                    // Recent test results
                    recentTestResultsCard
                }
                .padding(.horizontal)
            }
            .navigationTitle("Performans Analizi")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(AnalyticsViewModel.TimeRange.allCases, id: \.self) { range in
                            Button(action: {
                                viewModel.applyTimeRangeFilter(range)
                            }) {
                                HStack {
                                    Text(range.rawValue)
                                    if viewModel.selectedTimeRange == range {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                        Button(action: { showingAddTestResult = true }) {
                            Label("Deneme Sonucu Ekle", systemImage: "plus")
                        }
                    } label: {
                        HStack {
                            Text(viewModel.selectedTimeRange.rawValue)
                            Image(systemName: "chevron.down")
                        }
                        .font(.notasyonCallout)
                        .foregroundColor(NotasyonColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showingAddTestResult) {
                AddTestResultView(userViewModel: userViewModel)
            }
            .sheet(isPresented: $showingDetailView) {
                switch detailViewType {
                case .weakAreas:
                    WeakAreasDetailView(viewModel: viewModel)
                case .strengths:
                    StrengthsDetailView(viewModel: viewModel)
                case .testResults:
                    TestResultsDetailView(viewModel: viewModel)
                }
            }
        }
    }
    
    // MARK: - Score Prediction Card
    private var scorePredictionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Puan Tahmini")
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                Text("\(userViewModel.currentUser?.examType.rawValue ?? "")")
                    .font(.notasyonCallout)
                    .foregroundColor(NotasyonColors.primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(NotasyonColors.primary.opacity(0.1))
                    .cornerRadius(8)
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(String(format: "%.1f", viewModel.estimatedScore))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(NotasyonColors.text)
                
                Text(" / \(Int(userViewModel.currentUser?.targetScore ?? 0))")
                    .font(.notasyonTitle3)
                    .foregroundColor(NotasyonColors.secondaryText)
            }
            
            // Progress towards goal (clamped 0...1 to avoid ProgressView warnings)
            let target = max(1.0, userViewModel.currentUser?.targetScore ?? 1)
            let rawProgress = viewModel.estimatedScore / target
            let goalProgress: Double = {
                let clamped = min(max(rawProgress, 0.0), 1.0)
                return clamped.isFinite ? clamped : 0.0
            }()
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Hedef İlerleyişi")
                        .font(.notasyonCaption)
                        .foregroundColor(NotasyonColors.secondaryText)
                    
                    Spacer()
                    
                    Text("%\(Int(goalProgress * 100))")
                        .font(.notasyonCaption.bold())
                        .foregroundColor(
                            goalProgress < 0.5 ? NotasyonColors.error :
                            goalProgress < 0.8 ? NotasyonColors.warning :
                            NotasyonColors.success
                        )
                }
                
                ProgressView(value: min(max(goalProgress, 0.0), 1.0), total: 1.0)
                    .progressViewStyle(LinearProgressViewStyle(tint: 
                                                                goalProgress < 0.5 ? NotasyonColors.error :
                                                                goalProgress < 0.8 ? NotasyonColors.warning :
                                                                NotasyonColors.success))
            }
            
            Text("Sınava \(viewModel.examCountdown) gün kaldı")
                .font(.notasyonSubheadline)
                .foregroundColor(
                    viewModel.examCountdown < 30 ? NotasyonColors.error :
                        viewModel.examCountdown < 60 ? NotasyonColors.warning :
                        NotasyonColors.text
                )
                .padding(.top, 4)
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Subject Performance Card
    private var subjectPerformanceCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ders Performansı")
                .font(.notasyonHeadline)
                .foregroundColor(NotasyonColors.text)
            
            if viewModel.subjectPerformance.isEmpty {
                Text("Henüz veri yok")
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                // Subject performance chart
                Chart {
                    ForEach(viewModel.subjectPerformance) { performance in
                        BarMark(
                            x: .value("Ders", performance.subject.name),
                            y: .value("Başarı", performance.masteryLevel * 100)
                        )
                        .foregroundStyle(Color(performance.subject.color))
                        .cornerRadius(6)
                    }
                }
                .chartYScale(domain: 0...100)
                .chartYAxis {
                    AxisMarks(
                        values: .stride(by: 25)
                    ) { value in
                        if let intValue = value.as(Int.self) {
                            AxisValueLabel {
                                Text("%\(intValue)")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.secondaryText)
                            }
                        }
                        AxisGridLine()
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel {
                            // Use truncatedText modifier if needed
                            // Text(...).truncationMode(.tail)
                        }
                    }
                }
                .frame(height: 200)
                
                // Subject list with detailed stats
                ForEach(viewModel.subjectPerformance.prefix(3)) { performance in
                    HStack {
                        Circle()
                            .fill(Color(performance.subject.color))
                            .frame(width: 10, height: 10)
                        
                        Text(performance.subject.name)
                            .font(.notasyonSubheadline)
                            .foregroundColor(NotasyonColors.text)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("%\(Int(performance.masteryLevel * 100))")
                                .font(.notasyonSubheadline.bold())
                                .foregroundColor(NotasyonColors.text)
                            
                            HStack(spacing: 4) {
                                Text("\(performance.testsCompleted) test")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.tertiaryText)
                                
                                // Trend icon
                                Image(systemName: trendIcon(for: performance.trend))
                                    .font(.notasyonCaption)
                                    .foregroundColor(trendColor(for: performance.trend))
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                if viewModel.subjectPerformance.count > 3 {
                    Button(action: {
                        // Navigate to full subject performance view
                    }) {
                        Text("Tüm Dersleri Gör")
                            .font(.notasyonCallout)
                            .foregroundColor(NotasyonColors.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(NotasyonColors.primary.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Study Time Tracking Card
    private var studyTimeTrackingCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Çalışma Süresi Takibi")
                .font(.notasyonHeadline)
                .foregroundColor(NotasyonColors.text)
            
            if viewModel.weeklyStudyTime.isEmpty {
                Text("Henüz veri yok")
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                // Study time chart
                Chart {
                    ForEach(viewModel.weeklyStudyTime) { day in
                        BarMark(
                            x: .value("Gün", formatDate(day.date)),
                            y: .value("Dakika", day.minutes)
                        )
                        .foregroundStyle(NotasyonColors.primary.gradient)
                        .cornerRadius(6)
                    }
                    
                    RuleMark(
                        y: .value("Hedef", 180) // 3 saat = 180 dakika
                    )
                    .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 5]))
                    .foregroundStyle(NotasyonColors.accent)
                    .annotation(position: .top, alignment: .trailing) {
                        Text("Günlük Hedef")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.accent)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .stride(by: 60)) { value in
                        if let intValue = value.as(Int.self) {
                            AxisValueLabel {
                                Text("\(intValue / 60) sa")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.secondaryText)
                            }
                        }
                        AxisGridLine()
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 3)) { value in
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(formatDate(date))
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.secondaryText)
                            }
                        }
                        AxisGridLine()
                    }
                }
                .frame(height: 200)
                
                // Total study time this week
                let totalWeeklyMinutes = viewModel.weeklyStudyTime.reduce(0) { $0 + $1.minutes }
                let averageDailyMinutes = viewModel.weeklyStudyTime.isEmpty ? 0 : totalWeeklyMinutes / Double(viewModel.weeklyStudyTime.count)
                
                HStack(spacing: 12) {
                    // Total time
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bu Hafta")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.secondaryText)
                        
                        Text(formatStudyTime(totalWeeklyMinutes))
                            .font(.notasyonTitle3.bold())
                            .foregroundColor(NotasyonColors.text)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(12)
                    
                    // Daily average
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Günlük Ortalama")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.secondaryText)
                        
                        Text(formatStudyTime(averageDailyMinutes))
                            .font(.notasyonTitle3.bold())
                            .foregroundColor(NotasyonColors.text)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(NotasyonColors.secondaryBackground)
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Weak Areas Card
    private var weakAreasCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Geliştirilecek Alanlar")
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                Text("\(viewModel.weakAreas.count)")
                    .font(.notasyonCallout)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(NotasyonColors.error)
                    .cornerRadius(10)
            }
            
            if viewModel.weakAreas.isEmpty {
                Text("Geliştirilecek alan yok")
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(viewModel.weakAreas.prefix(2)) { area in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(area.topic.name)
                            .font(.notasyonSubheadline.bold())
                            .foregroundColor(NotasyonColors.text)
                        
                        Text(area.subject.name)
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.secondaryText)
                        
                        // Progress bar
                        ProgressView(value: area.masteryLevel)
                            .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.error))
                            .padding(.vertical, 4)
                        
                        Text("%\(Int(area.masteryLevel * 100))")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.error)
                    }
                    .padding()
                    .background(NotasyonColors.error.opacity(0.05))
                    .cornerRadius(12)
                }
                
                if viewModel.weakAreas.count > 2 {
                    Button(action: {
                        detailViewType = .weakAreas
                        showingDetailView = true
                    }) {
                        Text("Tümünü Gör")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.error)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Strengths Card
    private var strengthsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Güçlü Alanlar")
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                Text("\(viewModel.strengths.count)")
                    .font(.notasyonCallout)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(NotasyonColors.success)
                    .cornerRadius(10)
            }
            
            if viewModel.strengths.isEmpty {
                Text("Henüz güçlü alan yok")
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(viewModel.strengths.prefix(2)) { strength in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(strength.topic.name)
                            .font(.notasyonSubheadline.bold())
                            .foregroundColor(NotasyonColors.text)
                        
                        Text(strength.subject.name)
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.secondaryText)
                        
                        // Progress bar
                        ProgressView(value: strength.masteryLevel)
                            .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.success))
                            .padding(.vertical, 4)
                        
                        Text("%\(Int(strength.masteryLevel * 100))")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.success)
                    }
                    .padding()
                    .background(NotasyonColors.success.opacity(0.05))
                    .cornerRadius(12)
                }
                
                if viewModel.strengths.count > 2 {
                    Button(action: {
                        detailViewType = .strengths
                        showingDetailView = true
                    }) {
                        Text("Tümünü Gör")
                            .font(.notasyonCaption)
                            .foregroundColor(NotasyonColors.success)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Recent Test Results Card
    private var recentTestResultsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Son Test Sonuçları")
                    .font(.notasyonHeadline)
                    .foregroundColor(NotasyonColors.text)
                
                Spacer()
                
                Button(action: {
                    detailViewType = .testResults
                    showingDetailView = true
                }) {
                    Text("Tümü")
                        .font(.notasyonCallout)
                        .foregroundColor(NotasyonColors.primary)
                }
            }
            
            if viewModel.recentTestResults.isEmpty {
                Text("Henüz test sonucu yok")
                    .font(.notasyonBody)
                    .foregroundColor(NotasyonColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(viewModel.recentTestResults.prefix(3)) { result in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(result.topic?.name ?? "Test")
                                .font(.notasyonSubheadline.bold())
                                .foregroundColor(NotasyonColors.text)
                            
                            Text(result.subject.name)
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.secondaryText)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("%\(Int(result.testResult.score))")
                                .font(.notasyonSubheadline.bold())
                                .foregroundColor(
                                    result.testResult.score < 50 ? NotasyonColors.error :
                                        result.testResult.score < 70 ? NotasyonColors.warning :
                                        NotasyonColors.success
                                )
                            
                            Text(formatDate(result.date, includeTime: false))
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.tertiaryText)
                        }
                    }
                    .padding()
                    .background(NotasyonColors.background)
                    .cornerRadius(12)
                }
                
                // Test performance line chart
                Chart {
                    ForEach(viewModel.recentTestResults.prefix(10).reversed()) { result in
                        LineMark(
                            x: .value("Tarih", result.date),
                            y: .value("Skor", result.testResult.score)
                        )
                        .foregroundStyle(NotasyonColors.primary.gradient)
                        .symbol {
                            Circle()
                                .fill(NotasyonColors.primary)
                                .frame(width: 8, height: 8)
                        }
                    }
                }
                .chartYScale(domain: 0...100)
                .chartYAxis {
                    AxisMarks(values: .stride(by: 25)) { value in
                        if let intValue = value.as(Int.self) {
                            AxisValueLabel {
                                Text("%\(intValue)")
                                    .font(.notasyonCaption)
                                    .foregroundColor(NotasyonColors.secondaryText)
                            }
                        }
                        AxisGridLine()
                    }
                }
                .frame(height: 180)
                .padding(.top, 8)
            }
        }
        .padding()
        .background(NotasyonColors.secondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Helper Methods
    private func formatDate(_ date: Date, includeTime: Bool = true) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        
        if includeTime {
            formatter.dateFormat = "dd MMM"
        } else {
            formatter.dateFormat = "dd MMM"
        }
        
        return formatter.string(from: date)
    }
    
    private func formatStudyTime(_ minutes: Double) -> String {
        let hours = Int(minutes) / 60
        let mins = Int(minutes) % 60
        
        if hours > 0 {
            return "\(hours) sa \(mins) dk"
        } else {
            return "\(mins) dk"
        }
    }
    
    private func trendIcon(for trend: AnalyticsViewModel.SubjectPerformance.Trend) -> String {
        switch trend {
        case .up:
            return "arrow.up"
        case .down:
            return "arrow.down"
        case .stable:
            return "arrow.forward"
        }
    }
    
    private func trendColor(for trend: AnalyticsViewModel.SubjectPerformance.Trend) -> Color {
        switch trend {
        case .up:
            return NotasyonColors.success
        case .down:
            return NotasyonColors.error
        case .stable:
            return NotasyonColors.secondaryText
        }
    }
}

// MARK: - Detail Views

struct WeakAreasDetailView: View {
    @ObservedObject var viewModel: AnalyticsViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.weakAreas) { area in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(area.topic.name)
                                    .font(.notasyonHeadline)
                                    .foregroundColor(NotasyonColors.text)
                                
                                Text(area.subject.name)
                                    .font(.notasyonSubheadline)
                                    .foregroundColor(NotasyonColors.secondaryText)
                            }
                            
                            Spacer()
                            
                            Text("%\(Int(area.masteryLevel * 100))")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.error)
                        }
                        
                        // Progress bar
                        ProgressView(value: area.masteryLevel)
                            .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.error))
                            .padding(.vertical, 4)
                        
                        // Importance indicator
                        HStack {
                            Text("Önem: ")
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.secondaryText)
                            
                            Text(String(repeating: "★", count: area.importance))
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.warning)
                        }
                        
                        // Recommendation
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Öneri")
                                .font(.notasyonSubheadline.bold())
                                .foregroundColor(NotasyonColors.text)
                            
                            Text(area.recommendedAction)
                                .font(.notasyonSubheadline)
                                .foregroundColor(NotasyonColors.secondaryText)
                                .lineLimit(3)
                        }
                        .padding()
                        .background(NotasyonColors.error.opacity(0.05))
                        .cornerRadius(8)
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Geliştirilecek Alanlar")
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

struct StrengthsDetailView: View {
    @ObservedObject var viewModel: AnalyticsViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.strengths) { strength in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(strength.topic.name)
                                    .font(.notasyonHeadline)
                                    .foregroundColor(NotasyonColors.text)
                                
                                Text(strength.subject.name)
                                    .font(.notasyonSubheadline)
                                    .foregroundColor(NotasyonColors.secondaryText)
                            }
                            
                            Spacer()
                            
                            Text("%\(Int(strength.masteryLevel * 100))")
                                .font(.notasyonHeadline)
                                .foregroundColor(NotasyonColors.success)
                        }
                        
                        // Progress bar
                        ProgressView(value: strength.masteryLevel)
                            .progressViewStyle(LinearProgressViewStyle(tint: NotasyonColors.success))
                            .padding(.vertical, 4)
                        
                        // Streak
                        HStack {
                            Text("Doğru cevap serisi: ")
                                .font(.notasyonCaption)
                                .foregroundColor(NotasyonColors.secondaryText)
                            
                            Text("\(strength.correctStreak)")
                                .font(.notasyonCaption.bold())
                                .foregroundColor(NotasyonColors.success)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Güçlü Alanlar")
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

struct TestResultsDetailView: View {
    @ObservedObject var viewModel: AnalyticsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSubjectID: UUID?
    
    var body: some View {
        NavigationView {
            VStack {
                // Filter by subject
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        Button(action: {
                            selectedSubjectID = nil
                        }) {
                            Text("Tümü")
                                .font(.notasyonCallout)
                                .foregroundColor(selectedSubjectID == nil ? .white : NotasyonColors.primary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(selectedSubjectID == nil ? NotasyonColors.primary : NotasyonColors.primary.opacity(0.1))
                                )
                        }
                        
                        ForEach(viewModel.subjectPerformance) { performance in
                            Button(action: {
                                selectedSubjectID = performance.subject.id
                            }) {
                                Text(performance.subject.name)
                                    .font(.notasyonCallout)
                                    .foregroundColor(selectedSubjectID == performance.subject.id ? .white : Color(performance.subject.color))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(selectedSubjectID == performance.subject.id ? Color(performance.subject.color) : Color(performance.subject.color).opacity(0.1))
                                    )
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                List {
                    ForEach(filteredTestResults) { result in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(result.topic?.name ?? "Test")
                                        .font(.notasyonHeadline)
                                        .foregroundColor(NotasyonColors.text)
                                    
                                    Text(result.subject.name)
                                        .font(.notasyonSubheadline)
                                        .foregroundColor(NotasyonColors.secondaryText)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("%\(Int(result.testResult.score))")
                                        .font(.notasyonHeadline)
                                        .foregroundColor(
                                            result.testResult.score < 50 ? NotasyonColors.error :
                                                result.testResult.score < 70 ? NotasyonColors.warning :
                                                NotasyonColors.success
                                        )
                                    
                                    Text(formatDate(result.date))
                                        .font(.notasyonCaption)
                                        .foregroundColor(NotasyonColors.tertiaryText)
                                }
                            }
                            
                            Divider()
                            
                            // Test details
                            HStack(spacing: 20) {
                                statItem(
                                    label: "Doğru",
                                    value: "\(result.testResult.correctAnswers)",
                                    color: NotasyonColors.success
                                )
                                
                                statItem(
                                    label: "Yanlış",
                                    value: "\(result.testResult.wrongAnswers ?? max(result.testResult.totalQuestions - result.testResult.correctAnswers - (result.testResult.blankAnswers ?? 0), 0))",
                                    color: NotasyonColors.error
                                )
                                
                                statItem(
                                    label: "Boş",
                                    value: "\(result.testResult.blankAnswers ?? max(result.testResult.totalQuestions - result.testResult.correctAnswers - (result.testResult.wrongAnswers ?? 0), 0))",
                                    color: NotasyonColors.warning
                                )
                                
                                statItem(
                                    label: "Toplam",
                                    value: "\(result.testResult.totalQuestions)",
                                    color: NotasyonColors.primary
                                )
                                
                                if let time = result.testResult.timeTaken {
                                    statItem(
                                        label: "Süre",
                                        value: formatTestTime(time),
                                        color: NotasyonColors.secondary
                                    )
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Test Sonuçları")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var filteredTestResults: [AnalyticsViewModel.TestResultWithDetails] {
        guard let selectedID = selectedSubjectID else {
            return viewModel.recentTestResults
        }
        
        return viewModel.recentTestResults.filter { $0.subject.id == selectedID }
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
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "dd MMM yyyy HH:mm"
        return formatter.string(from: date)
    }
    
    private func formatTestTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return "\(minutes):\(secs < 10 ? "0" : "")\(secs)"
    }
}

#Preview {
    AnalyticsView(
        userViewModel: UserViewModel(),
        viewModel: AnalyticsViewModel()
    )
}
