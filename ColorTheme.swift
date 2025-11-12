import SwiftUI

extension Color {
    static let neonGreen = Color(hex: "#39FF14")
    static let neonPink = Color(hex: "#FF10F0")
    static let neonBlue = Color(hex: "#00F0FF")
    static let neonPurple = Color(hex: "#BC13FE")
    static let neonYellow = Color(hex: "#FFFF00")
    
    static let darkBg1 = Color(hex: "#0A0A0F")
    static let darkBg2 = Color(hex: "#12121A")
    static let darkBg3 = Color(hex: "#1A1A24")
    
    static let categoryHealth = Color(hex: "#FF3E7F")
    static let categoryExercise = Color(hex: "#39FF14")
    static let categoryStudy = Color(hex: "#00F0FF")
    static let categoryHobby = Color(hex: "#FF10F0")
    static let categoryProductivity = Color(hex: "#FFC700")
    static let categorySelfCare = Color(hex: "#BC13FE")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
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

extension LinearGradient {
    static let neonGradient = LinearGradient(
        colors: [.neonPink, .neonPurple, .neonBlue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let darkGradient = LinearGradient(
        colors: [.darkBg1, .darkBg2, .darkBg3],
        startPoint: .top,
        endPoint: .bottom
    )
}
