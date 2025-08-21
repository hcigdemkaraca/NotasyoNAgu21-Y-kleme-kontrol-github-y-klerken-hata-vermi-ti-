import Foundation

// Centralized, fixed weights for TYT topics (difficulty and importance)
// Values are intentionally constant and NOT user-adaptive
enum TopicWeights {
    // difficulty: 1-5, importance: 1-5
    private static let weights: [String: (difficulty: Int, importance: Int)] = [
        // Matematik – Problemler alt başlıkları
        "Sayı Problemleri": (3, 5),
        "Kesir Problemleri": (3, 5),
        "Yaş Problemleri": (4, 5),
        "Hareket ve Hız Problemleri": (4, 5),
        "İşçi-Emek Problemleri": (4, 5),
        "Yüzde Problemleri": (3, 4),
        "Kar-Zarar Problemleri": (3, 4),
        "Karışım Problemleri": (4, 4),
        "Grafik Problemleri": (3, 4),
        "Rutin Olmayan Problemler": (5, 4),

        // Matematik – genel
        "Temel Kavramlar": (2, 5),
        "Sayı Basamakları": (3, 5),
        "Bölme ve Bölünebilme": (3, 4),
        "EBOB – EKOK": (3, 4),
        "Rasyonel Sayılar": (2, 5),
        "Basit Eşitsizlikler": (3, 4),
        "Mutlak Değer": (3, 4),
        "Üslü Sayılar": (3, 5),
        "Köklü Sayılar": (3, 5),
        "Çarpanlara Ayırma": (3, 4),
        "Oran Orantı": (2, 4),
        "Denklem Çözme": (3, 5),
        "Kümeler – Kartezyen Çarpım": (3, 4),
        "Mantık": (2, 3),
        "Fonksiyonlar": (4, 4),
        "Polinomlar": (4, 4),
        "2. Dereceden Denklemler": (4, 4),
        "Permütasyon – Kombinasyon": (3, 4),
        "Olasılık": (3, 4),
        "Veri – İstatistik": (2, 3),

        // Türkçe – seçme
        "Paragraf": (3, 5),
        "Cümlede Anlam": (3, 5),
        "Sözcükte Anlam": (2, 5),
        "Yazım Kuralları": (2, 4),
        "Noktalama İşaretleri": (2, 4),
        "Anlatım Bozukluğu": (3, 5),

        // Fizik
        "Hareket ve Kuvvet": (4, 5),
        "Elektrik": (4, 5),
        "Optik": (3, 4),

        // Kimya – seçme
        "Kimyasal Tepkimelerde Hız": (4, 4),
        "Kimyasal Tepkimelerde Denge": (4, 4),
        "Asitler, Bazlar ve Tuzlar": (3, 4),

        // Biyoloji – seçme
        "Hücre ve Organeller – Madde Geçişleri": (3, 5),
        "Kalıtım": (4, 4),

        // Tarih – seçme
        "Kurtuluş Savaşı ve Cepheler": (3, 5),
        "Atatürk İlke ve İnkılapları": (3, 5),

        // Coğrafya – seçme
        "Harita Bilgisi": (3, 5),
        "Coğrafi Konum": (3, 5),
        "Türkiye'nin Yer Şekilleri": (3, 5)
    ]

    static func merged(from base: Topic) -> Topic {
        guard let override = weights[base.name] else { return base }
        var copy = base
        copy.difficultyLevel = override.difficulty
        copy.importance = override.importance
        return copy
    }
}


