import SwiftUI
import SwiftData

struct AddHabitView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var selectedEmoji = "⭐️"
    @State private var selectedCategory: HabitCategory = .health
    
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
                        
                        saveButton
                    }
                    .padding()
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("새 습관")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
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
                                        .frame(width: 75, height: 75)
                                    
                                    Circle()
                                        .stroke(LinearGradient.neonGradient, lineWidth: 2)
                                        .frame(width: 75, height: 75)
                                } else {
                                    Circle()
                                        .fill(.ultraThinMaterial)
                                        .frame(width: 75, height: 75)
                                }
                                
                                Text(emoji)
                                    .font(.system(size: 40))
                            }
                            .shadow(
                                color: selectedEmoji == emoji ? .neonPink.opacity(0.5) : .clear,
                                radius: 10
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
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
    
    // MARK: - Save Button
    
    private var saveButton: some View {
        Button(action: saveHabit) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark")
                    .font(.headline)
                
                Text("습관 만들기")
                    .font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(20)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [selectedCategory.color, selectedCategory.color.opacity(0.7)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    
                    LinearGradient(
                        colors: [.white.opacity(0.3), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            )
            .cornerRadius(20)
            .shadow(color: selectedCategory.color.opacity(0.5), radius: 20, x: 0, y: 10)
        }
        .disabled(name.isEmpty)
        .opacity(name.isEmpty ? 0.5 : 1.0)
    }
    
    // MARK: - Save Action
    
    private func saveHabit() {
        let habit = Habit(
            name: name,
            emoji: selectedEmoji,
            category: selectedCategory
        )
        
        modelContext.insert(habit)
        
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.success)
        
        dismiss()
    }
}

#Preview {
    AddHabitView()
        .modelContainer(for: Habit.self, inMemory: true)
}
