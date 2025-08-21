import SwiftUI

struct OnboardingView: View {
    @ObservedObject var userViewModel: UserViewModel
    @State private var currentPage = 0
    
    private let pages = [
        OnboardingPage(
            title: "Hoş Geldin!",
            subtitle: "NotasyoN ile YKS ve LGS başarısını yakala",
            imageName: "graduationcap.fill",
            description: "Kişiye özel çalışma planı, interaktif soru bankası ve detaylı performans analiziyle sınavlara hazırlanmanın en akıllı yolu."
        ),
        OnboardingPage(
            title: "Kişiselleştirilmiş Plan",
            subtitle: "Senin için özel hazırlanmış çalışma programı",
            imageName: "calendar.badge.clock",
            description: "Hedef puanın, kalan süren ve mevcut durumuna göre optimize edilmiş adaptif çalışma programı ile zamanını en verimli şekilde kullan."
        ),
        OnboardingPage(
            title: "Detaylı Analiz",
            subtitle: "Güçlü ve zayıf yönlerini keşfet",
            imageName: "chart.pie.fill",
            description: "Konulara göre ilerleme takibi, zayıf alanları tespit eden analitik dashboard ve görsel grafiklerle gelişimini izle."
        ),
        OnboardingPage(
            title: "Akıllı Soru Bankası",
            subtitle: "Binlerce soru ve çözüm",
            imageName: "doc.text.magnifyingglass",
            description: "Zorluk seviyesine göre kategorize edilmiş sorular, yanlış yaptığın soruları tekrar etme sistemi ve zamanlı mini sınavlarla sınav başarını artır."
        )
    ]
    
    var body: some View {
        ZStack {
            // Background with depth (2025 design language: soft vibrant gradient + blur)
            LinearGradient(
                colors: [NotasyonColors.primary, NotasyonColors.secondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .opacity(0.95)
            .ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Spacer()
                    if currentPage < pages.count {
                        Button("Atla") {
                            withAnimation {
                                currentPage = pages.count // Skip to registration
                            }
                        }
                        .font(.notasyonCallout.weight(.semibold))
                        .foregroundColor(.white)
                        .padding()
                    }
                }
                
                // Content
                if currentPage < pages.count {
                    // Onboarding carousel
                    TabView(selection: $currentPage) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            OnboardingPageView(page: pages[index])
                                .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                    .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
                    
                    // Next button
                    Button(action: {
                        withAnimation {
                            currentPage += 1
                        }
                    }) {
                        HStack(spacing: 8) {
                            Text("Devam")
                                .font(.notasyonHeadline)
                            Image(systemName: "arrow.right")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.18))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, 40)
                        .padding(.bottom)
                    }
                } else {
                    // Registration form
                    RegistrationView(userViewModel: userViewModel)
                        .transition(.move(edge: .trailing))
                }
            }
        }
    }
}

struct OnboardingPage: Identifiable {
    var id = UUID()
    var title: String
    var subtitle: String
    var imageName: String
    var description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text(page.title)
                .font(.notasyonDisplay)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.top, 60)
                .opacity(isAnimating ? 1 : 0)
                .offset(y: isAnimating ? 0 : -20)
            
            Text(page.subtitle)
                .font(.notasyonTitle3)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .opacity(isAnimating ? 1 : 0)
                .offset(y: isAnimating ? 0 : -15)
            
            Spacer()
            
            ZStack {
                Circle().fill(Color.white.opacity(0.12)).frame(width: 200, height: 200)
                Image(systemName: page.imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 140, height: 140)
                    .foregroundColor(.white)
            }
            .padding()
            .scaleEffect(isAnimating ? 1 : 0.8)
            .opacity(isAnimating ? 1 : 0)
            
            Spacer()
            
            Text(page.description)
                .font(.notasyonBody)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.bottom, 60)
                .opacity(isAnimating ? 1 : 0)
                .offset(y: isAnimating ? 0 : 20)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                isAnimating = true
            }
        }
        .onDisappear {
            isAnimating = false
        }
    }
}

struct RegistrationView: View {
    @ObservedObject var userViewModel: UserViewModel
    @State private var isRegistering = false
    
    var body: some View {
        VStack(spacing: 25) {
            Text("Profilini Oluştur")
                .font(.notasyonDisplay)
                .foregroundColor(.white)
                .padding(.top, 20)
            
            VStack(spacing: 16) {
                TextField("Adın", text: $userViewModel.newUserName)
                    .font(.notasyonBody)
                    .padding()
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(12)
                    .foregroundColor(.white)
                    .accentColor(.white)
                
                Picker("Sınav Türü", selection: $userViewModel.selectedExamType) {
                    ForEach(User.ExamType.allCases, id: \.self) { examType in
                        Text(examType.rawValue).tag(examType)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.vertical)
                
                VStack(alignment: .leading) {
                    Text("Hedef Puan: \(Int(userViewModel.targetScore))")
                        .foregroundColor(.white)
                        .font(.notasyonSubheadline)
                    
                    Slider(value: $userViewModel.targetScore, in: 300...500, step: 5)
                        .accentColor(.white)
                }
                
                VStack(alignment: .leading) {
                    Text("Sınav Tarihi")
                        .foregroundColor(.white)
                        .font(.notasyonSubheadline)
                    
                    DatePicker(
                        "",
                        selection: $userViewModel.examDate,
                        in: Date()...Date().addingTimeInterval(86400 * 365),
                        displayedComponents: .date
                    )
                    .datePickerStyle(WheelDatePickerStyle())
                    .labelsHidden()
                    .colorScheme(.dark)
                }
            }
            .padding(.horizontal, 30)
            
            Button(action: {
                guard !userViewModel.newUserName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                isRegistering = true
                if let _ = userViewModel.createNewUser() {
                    isRegistering = false
                } else {
                    isRegistering = false
                }
            }) {
                HStack {
                    if isRegistering {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .padding(.trailing, 10)
                    }
                    Text("Başla")
                    Image(systemName: "arrow.right")
                }
                .font(.notasyonHeadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(userViewModel.newUserName.isEmpty ? Color.white.opacity(0.12) : Color.white.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 40)
                .padding(.top, 20)
            }
            .disabled(userViewModel.newUserName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isRegistering)
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    OnboardingView(userViewModel: UserViewModel())
}
