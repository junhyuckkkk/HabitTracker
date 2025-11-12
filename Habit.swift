import Foundation
import SwiftData

@Model
final class Habit {
    var id: UUID
    var name: String
    var emoji: String
    var categoryRawValue: String
    var createdAt: Date
    var completionDates: [Date]
    
    init(name: String, emoji: String, category: HabitCategory = .other) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.categoryRawValue = category.rawValue
        self.createdAt = Date()
        self.completionDates = []
    }
    
    var category: HabitCategory {
        get { HabitCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }
    
    func toggleToday() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let index = completionDates.firstIndex(where: { calendar.isDate($0, inSameDayAs: today) }) {
            completionDates.remove(at: index)
        } else {
            completionDates.append(today)
        }
    }
    
    func isCompletedToday() -> Bool {
        let calendar = Calendar.current
        let today = Date()
        return completionDates.contains { calendar.isDate($0, inSameDayAs: today) }
    }
    
    func currentStreak() -> Int {
        guard !completionDates.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let sorted = completionDates.sorted(by: >)
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())
        
        for date in sorted {
            let completionDate = calendar.startOfDay(for: date)
            if calendar.isDate(completionDate, inSameDayAs: checkDate) {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else if completionDate < checkDate {
                break
            }
        }
        
        return streak
    }
}
enum HabitCategory: String, CaseIterable, Codable {
    case health = "건강"
    case exercise = "운동"
    case study = "공부"
    case hobby = "취미"
    case productivity = "생산성"
    case selfCare = "자기계발"
    case other = "기타"
    
    var color: Color {
        switch self {
        case .health: return .categoryHealth
        case .exercise: return .categoryExercise
        case .study: return .categoryStudy
        case .hobby: return .categoryHobby
        case .productivity: return .categoryProductivity
        case .selfCare: return .categorySelfCare
        case .other: return .white.opacity(0.5)
        }
    }
    
    var icon: String {
        switch self {
        case .health: return "heart.fill"
        case .exercise: return "figure.run"
        case .study: return "book.fill"
        case .hobby: return "paintbrush.fill"
        case .productivity: return "chart.bar.fill"
        case .selfCare: return "sparkles"
        case .other: return "star.fill"
        }
    }
    
    var displayName: String {
        return self.rawValue
    }
}
import SwiftUI
