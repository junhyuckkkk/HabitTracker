import SwiftUI
import SwiftData
import Charts

struct StatisticsView: View {
    
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @State private var selectedPeriod: TimePeriod = .week
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.darkGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        headerSection
                            .padding(.top, 20)
                        
                        periodSelector
                            .padding(.horizontal)
                        
                        // 전체 달성률 원형 차트
                        overallProgressCard
                            .padding(.horizontal)
                        
                        // 주간 히트맵
                        weeklyHeatmapCard
                            .padding(.horizontal)
                        
                        // Swift Charts 주간/월간 차트
                        swiftChartCard
                            .padding(.horizontal)
                        
                        // Streak 순위
                        streakLeaderboardCard
                            .padding(.horizontal)
                        
                        // 습관별 진행률 바
                        habitProgressBarsCard
                            .padding(.horizontal)
                    }
                    .padding(.bottom, 120)
                }
            }
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("통계")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            
            Text("당신의 성장을 확인하세요")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
    }
    
    // MARK: - Period Selector
    
    private var periodSelector: some View {
        HStack(spacing: 12) {
            ForEach(TimePeriod.allCases, id: \.self) { period in
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        selectedPeriod = period
                    }
                }) {
                    Text(period.rawValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(selectedPeriod == period ? .white : .white.opacity(0.6))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            selectedPeriod == period ?
                            LinearGradient.neonGradient :
                            LinearGradient(colors: [.white.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    // MARK: - Overall Progress Card (원형 차트)
    
    private var overallProgressCard: some View {
        VStack(spacing: 20) {
            Text("전체 달성률")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 30) {
                // 도넛 차트
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.2), lineWidth: 20)
                        .frame(width: 140, height: 140)
                    
                    Circle()
                        .trim(from: 0, to: overallCompletionRate)
                        .stroke(
                            AngularGradient(
                                colors: [.neonPink, .neonPurple, .neonBlue, .neonGreen, .neonPink],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 20, lineCap: .round)
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 1.0), value: overallCompletionRate)
                    
                    VStack(spacing: 4) {
                        Text("\(Int(overallCompletionRate * 100))")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        
                        Text("%")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    StatRow(
                        icon: "checkmark.circle.fill",
                        label: "완료한 습관",
                        value: "\(totalCompletions)",
                        color: .neonGreen
                    )
                    
                    StatRow(
                        icon: "flame.fill",
                        label: "최고 연속",
                        value: "\(maxStreak)일",
                        color: .orange
                    )
                    
                    StatRow(
                        icon: "star.fill",
                        label: "총 습관",
                        value: "\(habits.count)",
                        color: .neonPurple
                    )
                }
            }
        }
        .padding(24)
        .glassmorphism(cornerRadius: 24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [.neonPink.opacity(0.5), .neonBlue.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .neonBlue.opacity(0.3), radius: 20)
    }
    
    // MARK: - Weekly Heatmap (7일 히트맵)
    
    private var weeklyHeatmapCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("주간 활동 히트맵")
                .font(.headline)
                .foregroundStyle(.white)
            
            HStack(spacing: 8) {
                ForEach(last7Days, id: \.self) { date in
                    VStack(spacing: 8) {
                        Text(dayOfWeek(date))
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.5))
                        
                        RoundedRectangle(cornerRadius: 8)
                            .fill(heatmapColor(for: date))
                            .frame(height: 60)
                            .overlay(
                                Text("\(completionsOn(date))")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                            )
                            .shadow(
                                color: completionsOn(date) > 0 ? .neonGreen.opacity(0.5) : .clear,
                                radius: 10
                            )
                    }
                }
            }
        }
        .padding(24)
        .glassmorphism(cornerRadius: 24)
    }
    
    // MARK: - Swift Chart Card
    
    private var swiftChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(selectedPeriod == .week ? "주간 완료율" : "월간 완료율")
                .font(.headline)
                .foregroundStyle(.white)
            
            Chart {
                ForEach(Array(chartData.enumerated()), id: \.offset) { index, data in
                    BarMark(
                        x: .value("Period", data.label),
                        y: .value("Rate", data.rate * 100)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: data.isToday ? [.neonGreen, .neonBlue] : [.neonPink, .neonPurple],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .cornerRadius(8)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel {
                        if let intValue = value.as(Double.self) {
                            Text("\(Int(intValue))%")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let label = value.as(String.self) {
                            Text(label)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                }
            }
            .frame(height: 200)
        }
        .padding(24)
        .glassmorphism(cornerRadius: 24)
    }
    
    // MARK: - Streak Leaderboard (연속 달성 순위)
    
    private var streakLeaderboardCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("🔥 연속 달성 순위")
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Spacer()
                
                Text("TOP \(min(habits.count, 5))")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.orange.opacity(0.2))
                    .cornerRadius(6)
            }
            
            ForEach(Array(topStreakHabits.enumerated()), id: \.element.id) { index, habit in
                HStack(spacing: 12) {
                    // 순위 메달
                    ZStack {
                        Circle()
                            .fill(rankColor(index).opacity(0.2))
                            .frame(width: 40, height: 40)
                        
                        Text("\(index + 1)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(rankColor(index))
                    }
                    
                    Text(habit.emoji)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(habit.name)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                        
                        Text(habit.category.displayName)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.subheadline)
                        Text("\(habit.currentStreak())")
                            .font(.title3)
                            .fontWeight(.bold)
                    }
                    .foregroundStyle(.orange)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white.opacity(0.05))
                )
            }
        }
        .padding(24)
        .glassmorphism(cornerRadius: 24)
    }
    
    // MARK: - Habit Progress Bars (습관별 진행률 바)
    
    private var habitProgressBarsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("습관별 달성률")
                .font(.headline)
                .foregroundStyle(.white)
            
            ForEach(habits.sorted(by: { habitCompletionRate($0) > habitCompletionRate($1) })) { habit in
                VStack(spacing: 8) {
                    HStack {
                        Text(habit.emoji)
                            .font(.title3)
                        
                        Text(habit.name)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                        
                        Spacer()
                        
                        Text("\(Int(habitCompletionRate(habit) * 100))%")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(habit.category.color)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(.white.opacity(0.2))
                            
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [habit.category.color, habit.category.color.opacity(0.6)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * habitCompletionRate(habit))
                                .animation(.spring(response: 0.6), value: habitCompletionRate(habit))
                        }
                    }
                    .frame(height: 12)
                    
                    HStack {
                        Text("\(habit.completionDates.count)회 완료")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                        
                        Spacer()
                        
                        Text("\(daysSinceCreated(habit))일 중")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white.opacity(0.05))
                )
            }
        }
        .padding(24)
        .glassmorphism(cornerRadius: 24)
    }
    
    // MARK: - Computed Properties
    
    private var overallCompletionRate: CGFloat {
        guard !habits.isEmpty else { return 0 }
        
        var totalDays = 0
        var totalCompleted = 0
        
        for habit in habits {
            let days = daysSinceCreated(habit)
            totalDays += days
            totalCompleted += habit.completionDates.count
        }
        
        return totalDays > 0 ? CGFloat(totalCompleted) / CGFloat(totalDays) : 0
    }
    
    private var totalCompletions: Int {
        habits.reduce(0) { $0 + $1.completionDates.count }
    }
    
    private var maxStreak: Int {
        habits.map { $0.currentStreak() }.max() ?? 0
    }
    
    private var topStreakHabits: [Habit] {
        Array(habits.sorted { $0.currentStreak() > $1.currentStreak() }.prefix(5))
    }
    
    private var last7Days: [Date] {
        (0..<7).compactMap { day in
            Calendar.current.date(byAdding: .day, value: -day, to: Date())
        }.reversed()
    }
    
    private var chartData: [(label: String, rate: Double, isToday: Bool)] {
        let calendar = Calendar.current
        let today = Date()
        
        if selectedPeriod == .week {
            guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else {
                return []
            }
            
            let weekdays = ["월", "화", "수", "목", "금", "토", "일"]
            
            return (0..<7).map { dayOffset in
                guard let date = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else {
                    return (weekdays[dayOffset], 0.0, false)
                }
                
                let isToday = calendar.isDate(date, inSameDayAs: today)
                
                if date > today {
                    return (weekdays[dayOffset], 0.0, isToday)
                }
                
                var completed = 0
                var total = 0
                
                for habit in habits {
                    if habit.createdAt <= date {
                        total += 1
                        if habit.completionDates.contains(where: { calendar.isDate($0, inSameDayAs: date) }) {
                            completed += 1
                        }
                    }
                }
                
                let rate = total > 0 ? Double(completed) / Double(total) : 0
                return (weekdays[dayOffset], rate, isToday)
            }
        } else {
            return (0..<4).reversed().map { weekOffset in
                guard let weekStart = calendar.date(byAdding: .weekOfYear, value: -weekOffset, to: today) else {
                    return ("\(weekOffset + 1)주", 0.0, false)
                }
                
                var weekCompleted = 0
                var weekTotal = 0
                
                for habit in habits {
                    for dayOffset in 0..<7 {
                        if let date = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) {
                            if date > today { continue }
                            if habit.createdAt <= date {
                                weekTotal += 1
                                if habit.completionDates.contains(where: { calendar.isDate($0, inSameDayAs: date) }) {
                                    weekCompleted += 1
                                }
                            }
                        }
                    }
                }
                
                let rate = weekTotal > 0 ? Double(weekCompleted) / Double(weekTotal) : 0
                return ("\(4 - weekOffset)주", rate, weekOffset == 0)
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func habitCompletionRate(_ habit: Habit) -> Double {
        let days = daysSinceCreated(habit)
        return days > 0 ? Double(habit.completionDates.count) / Double(days) : 0
    }
    
    private func daysSinceCreated(_ habit: Habit) -> Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: habit.createdAt, to: Date()).day ?? 0
        return max(days + 1, 1)
    }
    
    private func completionsOn(_ date: Date) -> Int {
        habits.filter { habit in
            habit.completionDates.contains { Calendar.current.isDate($0, inSameDayAs: date) }
        }.count
    }
    
    private func heatmapColor(for date: Date) -> Color {
        let count = completionsOn(date)
        let rate = habits.isEmpty ? 0.0 : Double(count) / Double(habits.count)
        
        switch rate {
        case 0:
            return .white.opacity(0.1)
        case 0..<0.3:
            return .neonBlue.opacity(0.3)
        case 0.3..<0.6:
            return .neonPurple.opacity(0.5)
        case 0.6..<1.0:
            return .neonPink.opacity(0.7)
        default:
            return .neonGreen
        }
    }
    
    private func dayOfWeek(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }
    
    private func rankColor(_ index: Int) -> Color {
        switch index {
        case 0: return Color(hex: "#FFD700") // 금
        case 1: return Color(hex: "#C0C0C0") // 은
        case 2: return Color(hex: "#CD7F32") // 동
        default: return .white.opacity(0.7)
        }
    }
}

// MARK: - Time Period

enum TimePeriod: String, CaseIterable {
    case week = "주간"
    case month = "월간"
}

// MARK: - Stat Row

struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                
                Text(value)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
        }
    }
}

#Preview {
    StatisticsView()
        .modelContainer(for: Habit.self, inMemory: true)
}
