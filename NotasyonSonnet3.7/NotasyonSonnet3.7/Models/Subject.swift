import Foundation

struct Subject: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var topics: [Topic]
    var iconName: String
    var color: String // We'll use this color name to get Color from our theme
    var examType: User.ExamType
    
    // For Hashable compliance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Subject, rhs: Subject) -> Bool {
        lhs.id == rhs.id
    }
    
    static var sampleYKSSubjects: [Subject] {
        [
            Subject(name: "Matematik", topics: Topic.sampleMathTopics, iconName: "function", color: "Math", examType: .yks),
            Subject(name: "Türkçe", topics: Topic.sampleTurkishTopics, iconName: "text.book.closed", color: "Turkish", examType: .yks),
            Subject(name: "Fizik", topics: Topic.samplePhysicsTopics, iconName: "atom", color: "Physics", examType: .yks),
            Subject(name: "Kimya", topics: Topic.sampleChemistryTopics, iconName: "flask", color: "Chemistry", examType: .yks),
            Subject(name: "Biyoloji", topics: Topic.sampleBiologyTopics, iconName: "leaf", color: "Biology", examType: .yks),
            Subject(name: "Tarih", topics: Topic.sampleHistoryTopics, iconName: "clock", color: "History", examType: .yks),
            Subject(name: "Coğrafya", topics: Topic.sampleGeographyTopics, iconName: "globe.europe.africa", color: "Info", examType: .yks),
            Subject(name: "Felsefe", topics: Topic.samplePhilosophyTopics, iconName: "brain.head.profile", color: "Tertiary", examType: .yks),
            Subject(name: "Din Kültürü", topics: Topic.sampleReligionTopics, iconName: "hands.sparkles", color: "Social", examType: .yks)
        ]
    }
    
    static var sampleLGSSubjects: [Subject] {
        [
            Subject(name: "Matematik", topics: Topic.sampleMathTopicsLGS, iconName: "function", color: "Math", examType: .lgs),
            Subject(name: "Fen Bilimleri", topics: Topic.sampleScienceTopicsLGS, iconName: "atom", color: "Science", examType: .lgs),
            Subject(name: "Türkçe", topics: Topic.sampleTurkishTopicsLGS, iconName: "text.book.closed", color: "Turkish", examType: .lgs),
            Subject(name: "T.C. İnkılap Tarihi ve Atatürkçülük", topics: Topic.sampleRevolutionHistoryTopicsLGS, iconName: "clock", color: "History", examType: .lgs),
            Subject(name: "İngilizce", topics: Topic.sampleEnglishTopicsLGS, iconName: "globe", color: "English", examType: .lgs),
            Subject(name: "Din Kültürü ve Ahlak Bilgisi", topics: Topic.sampleReligionTopicsLGS, iconName: "hands.sparkles", color: "Social", examType: .lgs)
        ]
    }
}

struct Topic: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var difficultyLevel: Int // 1-5
    var importance: Int // 1-5, how important is this topic for the exam
    var questionCount: Int // How many questions are typically asked
    var estimatedStudyTime: TimeInterval // In seconds
    
    // For Hashable compliance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Topic, rhs: Topic) -> Bool {
        lhs.id == rhs.id
    }
    
    // Sample topics for YKS subjects
    static var sampleMathTopics: [Topic] {
        [
            Topic(name: "Temel Kavramlar", difficultyLevel: 2, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Sayı Basamakları", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Bölme ve Bölünebilme", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "EBOB – EKOK", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Rasyonel Sayılar", difficultyLevel: 2, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Basit Eşitsizlikler", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Mutlak Değer", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Üslü Sayılar", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Köklü Sayılar", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Çarpanlara Ayırma", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Oran Orantı", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Denklem Çözme", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            // Problemler alt başlıkları
            Topic(name: "Sayı Problemleri", difficultyLevel: 3, importance: 5, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Kesir Problemleri", difficultyLevel: 3, importance: 5, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Yaş Problemleri", difficultyLevel: 4, importance: 5, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Hareket ve Hız Problemleri", difficultyLevel: 4, importance: 5, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "İşçi-Emek Problemleri", difficultyLevel: 4, importance: 5, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Yüzde Problemleri", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Kar-Zarar Problemleri", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Karışım Problemleri", difficultyLevel: 4, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Grafik Problemleri", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Rutin Olmayan Problemler", difficultyLevel: 5, importance: 4, questionCount: 1, estimatedStudyTime: 5400),
            Topic(name: "Kümeler – Kartezyen Çarpım", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Mantık", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Fonksiyonlar", difficultyLevel: 4, importance: 4, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Polinomlar", difficultyLevel: 4, importance: 4, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "2. Dereceden Denklemler", difficultyLevel: 4, importance: 4, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Permütasyon – Kombinasyon", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Olasılık", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Veri – İstatistik", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600)
        ]
    }
    
    static var sampleTurkishTopics: [Topic] {
        [
            Topic(name: "Sözcükte Anlam", difficultyLevel: 2, importance: 5, questionCount: 4, estimatedStudyTime: 5400),
            Topic(name: "Söz Yorumu", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Deyim ve Atasözü", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Cümlede Anlam", difficultyLevel: 3, importance: 5, questionCount: 4, estimatedStudyTime: 7200),
            Topic(name: "Paragraf", difficultyLevel: 3, importance: 5, questionCount: 12, estimatedStudyTime: 10800),
            Topic(name: "Paragrafta Anlatım Teknikleri", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Düşünceyi Geliştirme Yolları", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Ses Bilgisi", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Yazım Kuralları", difficultyLevel: 2, importance: 4, questionCount: 3, estimatedStudyTime: 3600),
            Topic(name: "Noktalama İşaretleri", difficultyLevel: 2, importance: 4, questionCount: 3, estimatedStudyTime: 3600),
            Topic(name: "Sözcükte Yapı / Ekler", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Sözcük Türleri", difficultyLevel: 3, importance: 5, questionCount: 6, estimatedStudyTime: 9000),
            Topic(name: "Fiiller ve Çekim", difficultyLevel: 3, importance: 4, questionCount: 4, estimatedStudyTime: 7200),
            Topic(name: "Fiilimsi", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Fiilde Çatı", difficultyLevel: 3, importance: 3, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Sözcük Grupları", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Cümlenin Ögeleri", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Cümle Türleri", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Anlatım Bozukluğu", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400)
        ]
    }
    
    static var samplePhysicsTopics: [Topic] {
        [
            Topic(name: "Fizik Bilimine Giriş", difficultyLevel: 1, importance: 3, questionCount: 1, estimatedStudyTime: 1800),
            Topic(name: "Madde ve Özellikleri", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Sıvıların Kaldırma Kuvveti", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Basınç", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Isı, Sıcaklık ve Genleşme", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Hareket ve Kuvvet", difficultyLevel: 4, importance: 5, questionCount: 4, estimatedStudyTime: 10800),
            Topic(name: "Dinamik", difficultyLevel: 4, importance: 4, questionCount: 3, estimatedStudyTime: 9000),
            Topic(name: "İş, Güç ve Enerji", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Elektrik", difficultyLevel: 4, importance: 5, questionCount: 4, estimatedStudyTime: 10800),
            Topic(name: "Manyetizma", difficultyLevel: 4, importance: 4, questionCount: 2, estimatedStudyTime: 7200),
            Topic(name: "Dalgalar", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 7200),
            Topic(name: "Optik", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 7200)
        ]
    }
    
    static var sampleChemistryTopics: [Topic] {
        [
            Topic(name: "Kimyasal Türler Arası Etkileşimler", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Atom ve Periyodik Sistem", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Kimya Bilimi", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Maddenin Halleri", difficultyLevel: 3, importance: 3, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Doğa ve Kimya", difficultyLevel: 2, importance: 2, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Kimyanın Temel Kanunları ve Hesaplamalar", difficultyLevel: 4, importance: 5, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Karışımlar", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Asitler, Bazlar ve Tuzlar", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Kimya Her Yerde", difficultyLevel: 2, importance: 2, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Kimyasal Tepkimelerde Enerji", difficultyLevel: 4, importance: 4, questionCount: 2, estimatedStudyTime: 7200),
            Topic(name: "Kimyasal Tepkimelerde Hız", difficultyLevel: 4, importance: 4, questionCount: 2, estimatedStudyTime: 7200),
            Topic(name: "Kimyasal Tepkimelerde Denge", difficultyLevel: 4, importance: 4, questionCount: 2, estimatedStudyTime: 7200),
            Topic(name: "Modern Atom Teorisi", difficultyLevel: 4, importance: 3, questionCount: 1, estimatedStudyTime: 5400),
            Topic(name: "Gazlar", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Sıvı Çözeltiler ve Çözünürlük", difficultyLevel: 3, importance: 3, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Karbon Kimyasına Giriş", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Organik Bileşikler", difficultyLevel: 4, importance: 4, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Kimya ve Elektrik", difficultyLevel: 4, importance: 4, questionCount: 2, estimatedStudyTime: 7200),
            Topic(name: "Enerji Kaynakları ve Bilimsel Gelişmeler", difficultyLevel: 2, importance: 2, questionCount: 1, estimatedStudyTime: 3600)
        ]
    }
    
    static var sampleBiologyTopics: [Topic] {
        [
            Topic(name: "Canlıların Ortak Özellikleri", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Canlıların Temel Bileşenleri", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Hücre ve Organeller – Madde Geçişleri", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Canlıların Sınıflandırılması", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Hücrede Bölünme – Üreme", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Kalıtım", difficultyLevel: 4, importance: 4, questionCount: 2, estimatedStudyTime: 7200),
            Topic(name: "Bitki Biyolojisi", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 5400),
            Topic(name: "Ekosistem", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400)
        ]
    }
    
    static var sampleHistoryTopics: [Topic] {
        [
            Topic(name: "Tarih ve Zaman", difficultyLevel: 1, importance: 3, questionCount: 1, estimatedStudyTime: 1800),
            Topic(name: "İnsanlığın İlk Dönemleri", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "İlk ve Orta Çağlarda Türk Dünyası", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "İslam Medeniyetinin Doğuşu", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "İlk Türk İslam Devletleri", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Selçuklu Türkiyesi", difficultyLevel: 3, importance: 4, questionCount: 1, estimatedStudyTime: 5400),
            Topic(name: "Beylikten Devlete Osmanlı (1300-1453)", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Dünya Gücü Osmanlı (1453-1600)", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Osmanlı Devletinde Arayış Yılları", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "18. Yüzyılda Değişim ve Diplomasi", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "En Uzun Yüzyıl (1800-1922)", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Kurtuluş Savaşı ve Cepheler", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Atatürk İlke ve İnkılapları", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 7200)
        ]
    }
    
    static var sampleGeographyTopics: [Topic] {
        [
            Topic(name: "Doğa ve İnsan", difficultyLevel: 1, importance: 3, questionCount: 1, estimatedStudyTime: 1800),
            Topic(name: "Dünya'nın Şekli ve Hareketleri", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Coğrafi Konum", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Harita Bilgisi", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Atmosfer ve Sıcaklık", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "İklimler", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Basınç ve Rüzgarlar", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Nem, Yağış ve Buharlaşma", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "İç ve Dış Kuvvetler", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Su – Toprak ve Bitkiler", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Nüfus", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Göç", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Yerleşme", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Türkiye'nin Yer Şekilleri", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 7200),
            Topic(name: "Türkiye'nin İklimi ve Bitki Örtüsü", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400),
            Topic(name: "Ekonomik Faaliyetler", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Bölgeler ve Bölge Sınıflandırması", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Ulaşım Hatları ve Turizm", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Çevre ve Toplum – Doğal Afetler", difficultyLevel: 2, importance: 3, questionCount: 2, estimatedStudyTime: 3600)
        ]
    }
    
    static var samplePhilosophyTopics: [Topic] {
        [
            Topic(name: "Felsefenin Konusu ve Temel Soruları", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Bilgi Felsefesi", difficultyLevel: 3, importance: 5, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Varlık Felsefesi", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Ahlak Felsefesi", difficultyLevel: 3, importance: 4, questionCount: 3, estimatedStudyTime: 5400),
            Topic(name: "Sanat Felsefesi", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Din Felsefesi", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Siyaset Felsefesi", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Bilim Felsefesi", difficultyLevel: 3, importance: 4, questionCount: 2, estimatedStudyTime: 5400)
        ]
    }
    
    static var sampleReligionTopics: [Topic] {
        [
            Topic(name: "İnanç", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "İbadet", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Ahlak ve Değerler", difficultyLevel: 2, importance: 4, questionCount: 2, estimatedStudyTime: 3600),
            Topic(name: "Din, Kültür ve Medeniyet", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Hz. Muhammed (S.A.V.)", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Vahiy ve Akıl", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Dünya ve Ahiret", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Kur’an’a Göre Hz. Muhammed", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "İnançla İlgili Meseleler", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 5400),
            Topic(name: "Yahudilik ve Hristiyanlık", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "İslam ve Bilim", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Anadolu’da İslam – Tasavvufî Yorumlar", difficultyLevel: 3, importance: 3, questionCount: 1, estimatedStudyTime: 5400),
            Topic(name: "Güncel Dinî Meseleler", difficultyLevel: 2, importance: 3, questionCount: 1, estimatedStudyTime: 3600),
            Topic(name: "Hint ve Çin Dinleri", difficultyLevel: 2, importance: 2, questionCount: 1, estimatedStudyTime: 3600)
        ]
    }
    
    // Sample topics for LGS subjects
    static var sampleMathTopicsLGS: [Topic] {
        [
            Topic(name: "Sayılar ve İşlemler", difficultyLevel: 3, importance: 5, questionCount: 8, estimatedStudyTime: 7200),
            Topic(name: "Cebir", difficultyLevel: 4, importance: 5, questionCount: 6, estimatedStudyTime: 9000),
            Topic(name: "Geometri", difficultyLevel: 3, importance: 4, questionCount: 6, estimatedStudyTime: 7200)
        ]
    }
    
    static var sampleTurkishTopicsLGS: [Topic] {
        [
            Topic(name: "Paragraf", difficultyLevel: 3, importance: 5, questionCount: 10, estimatedStudyTime: 7200),
            Topic(name: "Dil Bilgisi", difficultyLevel: 2, importance: 4, questionCount: 8, estimatedStudyTime: 5400),
            Topic(name: "Sözcükte Anlam", difficultyLevel: 2, importance: 4, questionCount: 7, estimatedStudyTime: 5400)
        ]
    }
    
    static var sampleScienceTopicsLGS: [Topic] {
        [
            Topic(name: "Fizik Konuları", difficultyLevel: 3, importance: 5, questionCount: 8, estimatedStudyTime: 7200),
            Topic(name: "Kimya Konuları", difficultyLevel: 3, importance: 4, questionCount: 6, estimatedStudyTime: 5400),
            Topic(name: "Biyoloji Konuları", difficultyLevel: 2, importance: 4, questionCount: 6, estimatedStudyTime: 5400)
        ]
    }
    
    static var sampleRevolutionHistoryTopicsLGS: [Topic] {
        [
            Topic(name: "Bir Kahraman Doğuyor", difficultyLevel: 2, importance: 4, questionCount: 4, estimatedStudyTime: 3600),
            Topic(name: "Milli Uyanış: Yurdumuzun İşgaline Tepkiler", difficultyLevel: 3, importance: 5, questionCount: 5, estimatedStudyTime: 5400),
            Topic(name: "Milli Bir Destan: Ya İstiklal Ya Ölüm!", difficultyLevel: 3, importance: 5, questionCount: 6, estimatedStudyTime: 5400),
            Topic(name: "Atatürkçülük ve Türk İnkılabı", difficultyLevel: 3, importance: 5, questionCount: 6, estimatedStudyTime: 5400),
            Topic(name: "Atatürk Dönemi Türk Dış Politikası", difficultyLevel: 3, importance: 4, questionCount: 4, estimatedStudyTime: 3600)
        ]
    }
    
    static var sampleEnglishTopicsLGS: [Topic] {
        [
            Topic(name: "Kelime Bilgisi", difficultyLevel: 2, importance: 4, questionCount: 8, estimatedStudyTime: 5400),
            Topic(name: "Gramer", difficultyLevel: 3, importance: 5, questionCount: 10, estimatedStudyTime: 7200),
            Topic(name: "Okuma Anlama", difficultyLevel: 3, importance: 4, questionCount: 7, estimatedStudyTime: 5400)
        ]
    }

    static var sampleReligionTopicsLGS: [Topic] {
        [
            Topic(name: "İnanç", difficultyLevel: 2, importance: 4, questionCount: 6, estimatedStudyTime: 3600),
            Topic(name: "İbadet", difficultyLevel: 2, importance: 4, questionCount: 6, estimatedStudyTime: 3600),
            Topic(name: "Ahlak ve Değerler", difficultyLevel: 2, importance: 4, questionCount: 6, estimatedStudyTime: 3600)
        ]
    }
}
