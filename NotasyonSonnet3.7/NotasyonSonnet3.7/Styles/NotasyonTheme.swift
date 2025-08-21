import SwiftUI

enum NotasyonTheme: String, CaseIterable {
    case system
    case light
    case dark
    case energy // Special theme for motivation
    case focus // Distraction-free theme
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light, .energy: return .light
        case .dark, .focus: return .dark
        }
    }
    
    static var current: NotasyonTheme {
        get {
            let storedValue = UserDefaults.standard.string(forKey: "app_theme") ?? "system"
            return NotasyonTheme(rawValue: storedValue) ?? .system
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "app_theme")
        }
    }
}

struct NotasyonColors {
    // Primary brand colors
    static let primary = Color("Primary") // Adaptable brand color
    static let secondary = Color("Secondary") // Secondary brand color
    static let tertiary = Color("Tertiary") // Tertiary brand color
    static let accent = Color.accentColor // Use system accent to avoid missing asset warnings
    
    // UI element colors
    static let background = Color("Background")
    static let secondaryBackground = Color("SecondaryBackground")
    static let groupedBackground = Color("GroupedBackground")
    
    // Text colors
    static let text = Color("TextPrimary")
    static let secondaryText = Color("TextSecondary")
    static let tertiaryText = Color("TextTertiary")
    
    // Semantic colors
    static let success = Color("Success")
    static let warning = Color("Warning")
    static let error = Color("Error")
    static let info = Color("Info")
    
    // Subject colors
    static let math = Color("Math")
    static let turkish = Color("Turkish")
    static let science = Color("Science")
    static let social = Color("Social")
    static let english = Color("English")
    static let physics = Color("Physics")
    static let chemistry = Color("Chemistry")
    static let biology = Color("Biology")
    static let history = Color("History")
    
    // Dynamic time-based colors
    static var timeBasedAccent: Color {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 5..<8: return Color(hex: "#FF9D76") // Dawn
        case 8..<12: return Color(hex: "#FFD166") // Morning
        case 12..<15: return Color(hex: "#06D6A0") // Midday
        case 15..<18: return Color(hex: "#118AB2") // Afternoon
        case 18..<21: return Color(hex: "#073B4C") // Evening
        default: return Color(hex: "#7209B7") // Night
        }
    }
}

// Extended Color initializer for hex colors
extension Color {
    init(hex: String) {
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
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Font styles for the app
extension Font {
    // 2025 Apple Design-guided rounded typography
    // Display/large titles
    static let notasyonDisplay = Font.system(size: 44, weight: .bold, design: .rounded)
    static let notasyonLargeTitle = Font.system(.largeTitle, design: .rounded).weight(.bold)
    static let notasyonTitle = Font.system(.title, design: .rounded).weight(.semibold)
    static let notasyonTitle2 = Font.system(.title2, design: .rounded).weight(.semibold)
    static let notasyonTitle3 = Font.system(.title3, design: .rounded).weight(.semibold)
    
    // Body text
    static let notasyonHeadline = Font.system(.headline, design: .rounded)
    static let notasyonBody = Font.system(.body, design: .rounded)
    static let notasyonCallout = Font.system(.callout, design: .rounded)
    static let notasyonSubheadline = Font.system(.subheadline, design: .rounded)
    static let notasyonFootnote = Font.system(.footnote, design: .rounded)
    static let notasyonCaption = Font.system(.caption, design: .rounded)
    static let notasyonCaption2 = Font.system(.caption2, design: .rounded)
}

// View modifiers for consistent styling
struct CardModifier: ViewModifier {
    var padding: CGFloat = 16
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(NotasyonColors.secondaryBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var isWide: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.notasyonBody.weight(.semibold))
            .foregroundColor(.white)
            .padding(.vertical, 12)
            .padding(.horizontal, isWide ? 30 : 16)
            .frame(maxWidth: isWide ? .infinity : nil)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(NotasyonColors.primary)
                    .opacity(configuration.isPressed ? 0.8 : 1)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var isWide: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.notasyonBody.weight(.semibold))
            .foregroundColor(NotasyonColors.primary)
            .padding(.vertical, 12)
            .padding(.horizontal, isWide ? 30 : 16)
            .frame(maxWidth: isWide ? .infinity : nil)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(NotasyonColors.primary, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        self.modifier(CardModifier(padding: padding))
    }
    
    func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    // Adds subtle spring animation when appearing
    func springyTransition() -> some View {
        self.transition(
            .asymmetric(
                insertion: .scale(scale: 0.95).combined(with: .opacity).animation(.spring(response: 0.4, dampingFraction: 0.7)),
                removal: .opacity.animation(.easeOut(duration: 0.2))
            )
        )
    }
    
    // Subtle scaling effect on tap for interactive elements
    func pressAction(onPress: @escaping () -> Void) -> some View {
        self.onTapGesture {
            withAnimation(.easeInOut(duration: 0.1)) {
                onPress()
            }
        }
    }
}
