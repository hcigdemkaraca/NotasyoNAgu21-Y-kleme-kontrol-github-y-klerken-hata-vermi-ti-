import ActivityKit
import Foundation
import SwiftUI

// Live Activity için veri modeli
struct StudyActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic data for Live Activity
        var studyDuration: TimeInterval // Çalışma süresi (saniye)
        var currentTime: Date // Güncel zaman
        var isActive: Bool // Çalışma aktif mi
        var currentBreak: Bool // Mola durumunda mı
        var targetDuration: TimeInterval // Hedef çalışma süresi
        var completionPercentage: Double // Tamamlanma yüzdesi
    }
    
    // Static data for Live Activity
    var subjectName: String // Ders adı
    var subjectColor: String // Ders rengi (hex)
    var sessionType: String // Çalışma türü (Ders, Test, Tekrar)
    var startTime: Date // Başlangıç zamanı
    var plannedDuration: TimeInterval // Planlanan süre
    var userName: String // Kullanıcı adı
}

// Widget renk helper
struct WidgetColor {
    static func fromHex(_ hex: String) -> Color {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        return Color(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Çalışma türleri
enum StudySessionType: String, CaseIterable {
    case lesson = "Ders"
    case test = "Test"
    case review = "Tekrar"
    case pomodoro = "Pomodoro"
    
    var icon: String {
        switch self {
        case .lesson: return "book"
        case .test: return "doc.text"
        case .review: return "arrow.clockwise"
        case .pomodoro: return "timer"
        }
    }
    
    var color: Color {
        switch self {
        case .lesson: return WidgetColor.fromHex("007AFF")
        case .test: return WidgetColor.fromHex("FF9500") 
        case .review: return WidgetColor.fromHex("34C759")
        case .pomodoro: return WidgetColor.fromHex("FF3B30")
        }
    }
}
