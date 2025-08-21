import SwiftUI

struct AddTestResultView: View {
    @ObservedObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedSubject: Subject?
    @State private var selectedTopicName: String = ""
    @State private var totalQuestions: Int = 20
    @State private var correctAnswers: Int = 15
    @State private var wrongAnswers: Int = 5
    @State private var blankAnswers: Int = 0
    @State private var date = Date()
    @State private var timeTaken: Double = 1800 // seconds
    
    var body: some View {
        NavigationView {
            Form {
                Section("Deneme Bilgileri") {
                    Picker("Ders", selection: Binding(get: {
                        selectedSubject
                    }, set: { newValue in
                        selectedSubject = newValue
                        if let firstTopic = newValue?.topics.first?.name {
                            selectedTopicName = firstTopic
                        } else {
                            selectedTopicName = ""
                        }
                    })) {
                        Text("Seçiniz").tag(nil as Subject?)
                        if let subjects = userViewModel.currentUser?.studyProgress.map({ $0.subject }) {
                            ForEach(subjects) { subject in
                                Text(subject.name).tag(subject as Subject?)
                            }
                        }
                    }
                    
                    if let subject = selectedSubject {
                        Picker("Konu", selection: $selectedTopicName) {
                            // Varsayılan olarak ilk konu seçilir
                            ForEach(subject.topics.map { $0.name }, id: \.self) { name in
                                Text(name).tag(name)
                            }
                        }
                    }
                    
                    Stepper(value: $totalQuestions, in: 5...200, step: 5) {
                        HStack { Text("Toplam Soru"); Spacer(); Text("\(totalQuestions)") }
                    }
                    Stepper(value: $correctAnswers, in: 0...totalQuestions) {
                        HStack { Text("Doğru Sayısı"); Spacer(); Text("\(correctAnswers)") }
                    }
                    Stepper(value: $wrongAnswers, in: 0...max(0, totalQuestions - correctAnswers - blankAnswers)) {
                        HStack { Text("Yanlış Sayısı"); Spacer(); Text("\(wrongAnswers)") }
                    }
                    Stepper(value: $blankAnswers, in: 0...max(0, totalQuestions - correctAnswers - wrongAnswers)) {
                        HStack { Text("Boş Sayısı"); Spacer(); Text("\(blankAnswers)") }
                    }
                    DatePicker("Tarih", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    
                    VStack(alignment: .leading) {
                        Text("Süre: \(formatTime(timeTaken))")
                        Slider(value: $timeTaken, in: 300...14400, step: 60)
                    }
                }
                
                Section {
                    Button("Kaydet") {
                        if let subject = selectedSubject {
                            userViewModel.addTestResult(
                                subjectID: subject.id,
                                topicID: selectedTopicName.isEmpty ? nil : selectedTopicName,
                                totalQuestions: totalQuestions,
                                correctAnswers: correctAnswers,
                                wrongAnswers: wrongAnswers,
                                blankAnswers: blankAnswers,
                                date: date,
                                timeTaken: timeTaken
                            )
                            dismiss()
                        }
                    }
                    .disabled(selectedSubject == nil)
                }
            }
            .navigationTitle("Deneme Sonucu Ekle")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) { Button("Kapat") { dismiss() } }
            }
        }
        .onChange(of: totalQuestions) { _, _ in normalizeCounts() }
        .onChange(of: correctAnswers) { _, _ in normalizeCounts() }
        .onChange(of: wrongAnswers) { _, _ in normalizeCounts() }
        .onChange(of: blankAnswers) { _, _ in normalizeCounts() }
    }
    
    private func formatTime(_ seconds: Double) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func normalizeCounts() {
        // Ensure all values are within logical bounds and sum does not exceed totalQuestions
        if correctAnswers > totalQuestions { correctAnswers = totalQuestions }
        if correctAnswers < 0 { correctAnswers = 0 }
        let remainingAfterCorrect = max(totalQuestions - correctAnswers, 0)
        if wrongAnswers > remainingAfterCorrect { wrongAnswers = remainingAfterCorrect }
        if wrongAnswers < 0 { wrongAnswers = 0 }
        let remainingAfterWrong = max(remainingAfterCorrect - wrongAnswers, 0)
        if blankAnswers > remainingAfterWrong { blankAnswers = remainingAfterWrong }
        if blankAnswers < 0 { blankAnswers = 0 }
    }
}


