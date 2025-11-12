
import SwiftUI
import SwiftData

struct EditHabitView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var habit: Habit
    
    @State private var name: String
    @State private var selectedEmoji: String
    @State private var selectedCategory: HabitCategory
    @State private var showDeleteAlert = false
    
    init(habit: Habit) {
        self.habit = habit
        _name = State(initialValue: habit.name)
        _selectedEmoji = State(initialValue: habit.emoji)
        _selectedCategory = State(initialValue: habit.category)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.darkGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        previewCard
                            .padding(.top, 20)
                        
                        nameInputSection
                        
                        emojiSelectionSection
                        
                        categorySelectionSection
                        
                        statsSection
                        
                        deleteButton
                    }
                    .padding()
                }
            }
            .navigationTitle("습관 편집")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("취소") {
                        dismiss()
                    }
                    .foregroundStyle(.white.opacity(0.7))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("저장") {
                        saveChanges()
                    }
                    .foregroundStyle(.green)
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
            .alert("습관 삭제", isPresented: $showDeleteAlert) {
                Button("취소", role: .cancel) { }
                Button("삭제", role: .destructive) {
                    deleteHabit()
                }
            } message: {
                Text("이 습관을 정말 삭제하시겠습니까?\n모든 기록이 사라집니다.")
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Preview Card
    
    private var previewCard: some View {
        VStack(spacing: 16) {
            Text("미리보기")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
            
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(
                                LinearGradient(
                                    colors: [selectedCategory.color.opacity(0.3), selectedCategory.color.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [selectedCategory.color.opacity(0.5), selectedCategory.color.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: selectedCategory.color.opacity(0.4), radius: 20, x: 0, y: 10)
                
                VStack(spacing: 12) {
                    Text(selectedEmoji)
                        .font(.system(size: 60))
                        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    Text(name.isEmpty ? "습관 이름" : name)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                    
                    Text(selectedCategory.displayName)
                        .font(.caption)
                        .foregroundStyle(selectedCategory.color)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(selectedCategory.color.opacity(0.2))
                        .cornerRadius(8)
                }
                .padding(30)
            }
            .frame(height: 200)
        }
    }
    
    // MARK: - Name Input
    
    private var nameInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("습관 이름", systemImage: "pencil")
                .font(.headline)
                .foregroundStyle(.white)
            
            TextField("예: 물 마시기", text: $name)
                .font(.body)
                .foregroundStyle(.white)
                .padding(16)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                        
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.3), .white.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                )
        }
    }
    
    // MARK: - Emoji Selection
    
    private var emojiSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("이모지 선택", systemImage: "face.smiling")
                .font(.headline)
                .foregroundStyle(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(emojiOptions, id: \.self) { emoji in
                        Button(action: {
                            withAnimation(.spring(response: 0.3)) {
                                selectedEmoji = emoji
                            }
                        }) {
                            Text(emoji)
                                .font(.system(size: 40))
                                .frame(width: 70, height: 70)
                                .background(
                                    ZStack {
                                        if selectedEmoji == emoji {
                                            Circle()
                                                .fill(
                                                    LinearGradient(
                                                        colors: [.neonPink.opacity(0.3), .neonBlue.opacity(0.2)],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                            
                                            Circle()
                                                .stroke(LinearGradient.neonGradient, lineWidth: 2)
                                        } else {
                                            Circle()
                                                .fill(.ultraThinMaterial)
                                        }
                                    }
                                )
                                .shadow(
                                    color: selectedEmoji == emoji ? .neonPink.opacity(0.5) : .clear,
                                    radius: 10
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    private let emojiOptions = [
        "💧", "💪", "📚", "🎨", "🧘", "🏃", "🎯", "⭐️",
        "🌟", "✨", "🔥", "💎", "🎵", "📝", "☕️", "🌱"
    ]
    
    // MARK: - Category Selection
    
    private var categorySelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("카테고리", systemImage: "folder")
                .font(.headline)
                .foregroundStyle(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(HabitCategory.allCases, id: \.self) { category in
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            selectedCategory = category
                        }
                    }) {
                        VStack(spacing: 8) {
                            Image(systemName: category.icon)
                                .font(.title2)
                            
                            Text(category.displayName)
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(selectedCategory == category ? .white : .white.opacity(0.7))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            ZStack {
                                if selectedCategory == category {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.ultraThinMaterial)
                                    
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(
                                            LinearGradient(
                                                colors: [category.color.opacity(0.3), category.color.opacity(0.1)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(category.color, lineWidth: 2)
                                } else {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.ultraThinMaterial)
                                }
                            }
                        )
                        .shadow(
                            color: selectedCategory == category ? category.color.opacity(0.3) : .clear,
                            radius: 10
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Stats Section
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("통계", systemImage: "chart.bar.fill")
                .font(.headline)
                .foregroundStyle(.white)
            
            HStack(spacing: 12) {
                StatBox(
                    icon: "flame.fill",
                    value: "\(habit.currentStreak())",
                    label: "연속",
                    color: .orange
                )
                
                StatBox(
                    icon: "checkmark.circle.fill",
                    value: "\(habit.completionDates.count)",
                    label: "총 완료",
                    color: .neonGreen
                )
                
                StatBox(
                    icon: "calendar",
                    value: "\(daysSinceCreated)",
                    label: "경과 일수",
                    color: .neonBlue
                )
            }
        }
    }
    
    private var daysSinceCreated: Int {
        let days = Calendar.current.dateComponents([.day], from: habit.createdAt, to: Date()).day ?? 0
        return days + 1
    }
    
    // MARK: - Delete Button
    
    private var deleteButton: some View {
        Button(action: {
            showDeleteAlert = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: "trash.fill")
                    .font(.headline)
                
                Text("습관 삭제")
                    .font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(20)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [.red.opacity(0.8), .red.opacity(0.6)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    
                    LinearGradient(
                        colors: [.white.opacity(0.2), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            )
            .cornerRadius(20)
            .shadow(color: .red.opacity(0.4), radius: 20, x: 0, y: 10)
        }
    }
    
    // MARK: - Actions
    
    private func saveChanges() {
        habit.name = name
        habit.emoji = selectedEmoji
        habit.category = selectedCategory
        
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.success)
        
        dismiss()
    }
    
    private func deleteHabit() {
        modelContext.delete(habit)
        
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.warning)
        
        dismiss()
    }
}

// MARK: - Stat Box Component

struct StatBox: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
}

#Preview {
    let habit = Habit(name: "물 마시기", emoji: "💧")
    return EditHabitView(habit: habit)
        .modelContainer(for: Habit.self, inMemory: true)
}
