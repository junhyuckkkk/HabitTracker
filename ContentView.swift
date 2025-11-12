import SwiftUI
import SwiftData

struct ContentView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    
    @State private var habitToDelete: Habit?
    @State private var showDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.darkGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        headerSection
                            .padding(.top, 20)
                        
                        if !habits.isEmpty {
                            progressCard
                                .padding(.horizontal)
                        }
                        
                        habitGridSection
                            .padding(.horizontal)
                    }
                    .padding(.bottom, 200) // 광고 + 탭바 공간
                }
            }
            .navigationBarHidden(true)
            .overlay {
                if habits.isEmpty {
                    emptyStateView
                }
            }
            .alert("습관 삭제", isPresented: $showDeleteAlert) {
                Button("취소", role: .cancel) {
                    habitToDelete = nil
                }
                Button("삭제", role: .destructive) {
                    if let habit = habitToDelete {
                        deleteHabit(habit)
                    }
                }
            } message: {
                Text("이 습관을 정말 삭제하시겠습니까?\n모든 기록이 사라집니다.")
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greeting)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            Text("오늘도 습관을 만들어가요 ✨")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "좋은 아침이에요 ☀️"
        case 12..<17: return "좋은 오후예요 🌤️"
        case 17..<21: return "좋은 저녁이에요 🌆"
        default: return "늦은 밤이네요 🌙"
        }
    }
    
    // MARK: - Progress Card
    
    private var progressCard: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("오늘의 진행")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                    
                    Text("\(todayCompleted)/\(habits.count)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.2), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: progressPercentage)
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "#39FF14"), Color(hex: "#00F0FF")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.6), value: progressPercentage)
                    
                    Text("\(Int(progressPercentage * 100))%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(24)
        .glassmorphism(cornerRadius: 24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [Color(hex: "#FF10F0").opacity(0.5), Color(hex: "#00F0FF").opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color(hex: "#00F0FF").opacity(0.3), radius: 20, x: 0, y: 10)
    }
    
    private var todayCompleted: Int {
        habits.filter { $0.isCompletedToday() }.count
    }
    
    private var progressPercentage: CGFloat {
        guard !habits.isEmpty else { return 0 }
        return CGFloat(todayCompleted) / CGFloat(habits.count)
    }
    
    // MARK: - Habit Grid Section (2열 그리드!)
    
    private var habitGridSection: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ],
            spacing: 12
        ) {
            ForEach(habits) { habit in
                CompactHabitCard(habit: habit)
                    .id(habit.id) // 성능 최적화
            }
        }
    }
    
    // MARK: - Empty State View
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#00F0FF").opacity(0.3), Color(hex: "#BC13FE").opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "sparkles")
                    .font(.system(size: 50))
                    .foregroundStyle(.white)
            }
            
            VStack(spacing: 8) {
                Text("첫 습관을 만들어보세요!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                Text("우측 하단 + 버튼을 눌러 시작하세요")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }
    
    // MARK: - Delete Action
    
    private func deleteHabit(_ habit: Habit) {
        withAnimation(.spring(response: 0.3)) {
            modelContext.delete(habit)
            habitToDelete = nil
        }
        
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.warning)
    }
}

// MARK: - Compact Habit Card (2열 그리드용, 편집 버튼 포함)

struct CompactHabitCard: View {
    @Bindable var habit: Habit
    @State private var showingEditSheet = false
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 0) {
            // 메인 콘텐츠
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    habit.toggleToday()
                }
            }) {
                VStack(spacing: 12) {
                    // 이모지
                    Text(habit.emoji)
                        .font(.system(size: 44))
                        .shadow(color: .black.opacity(0.3), radius: 5)
                    
                    // 이름
                    Text(habit.name)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .frame(height: 36)
                    
                    // 연속 일수
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.caption2)
                        Text("\(habit.currentStreak())일")
                            .font(.caption2)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(habit.currentStreak() > 0 ? .orange : .white.opacity(0.5))
                    
                    // 7일 미니 차트
                    HStack(spacing: 2) {
                        ForEach(last7Days, id: \.self) { date in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(isCompleted(date) ? Color(hex: "#39FF14") : .white.opacity(0.2))
                                .frame(width: 4, height: isCompleted(date) ? 16 : 8)
                        }
                    }
                    
                    // 체크 아이콘
                    ZStack {
                        Circle()
                            .fill(habit.isCompletedToday() ?
                                  LinearGradient(colors: [Color(hex: "#FF10F0"), Color(hex: "#00F0FF")], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                    LinearGradient(colors: [.white.opacity(0.1)], startPoint: .top, endPoint: .bottom))
                            .frame(width: 40, height: 40)
                        
                        if habit.isCompletedToday() {
                            Image(systemName: "checkmark")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                    }
                    .shadow(color: habit.isCompletedToday() ? Color(hex: "#39FF14").opacity(0.5) : .clear, radius: 10)
                }
                .padding(.vertical, 16)
                .padding(.horizontal, 12)
            }
            .buttonStyle(.plain)
            
            Divider()
                .background(.white.opacity(0.1))
            
            // 편집 버튼
            Button(action: {
                showingEditSheet = true
                
                let feedback = UIImpactFeedbackGenerator(style: .light)
                feedback.impactOccurred()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "pencil")
                        .font(.caption)
                    Text("편집")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            .buttonStyle(.plain)
        }
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                habit.isCompletedToday() ? Color(hex: "#39FF14").opacity(0.2) : .white.opacity(0.08),
                                habit.isCompletedToday() ? Color(hex: "#00F0FF").opacity(0.1) : .white.opacity(0.03)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                if habit.isCompletedToday() {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "#39FF14"), Color(hex: "#00F0FF")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                }
            }
        )
        .shadow(
            color: habit.isCompletedToday() ? Color(hex: "#39FF14").opacity(0.3) : .clear,
            radius: 12,
            x: 0,
            y: 6
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .sheet(isPresented: $showingEditSheet) {
            EditHabitView(habit: habit)
        }
    }
    
    private var last7Days: [Date] {
        (0..<7).compactMap { day in
            Calendar.current.date(byAdding: .day, value: -day, to: Date())
        }.reversed()
    }
    
    private func isCompleted(_ date: Date) -> Bool {
        habit.completionDates.contains {
            Calendar.current.isDate($0, inSameDayAs: date)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
