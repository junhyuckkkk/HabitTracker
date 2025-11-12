import SwiftUI

struct TabBarView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            // 탭 콘텐츠
            TabView(selection: $selectedTab) {
                ContentView()
                    .tag(0)
                
                StatisticsView()
                    .tag(1)
            }
            .ignoresSafeArea()
            
            // 하단 고정 레이아웃
            VStack(spacing: 0) {
                Spacer()
                
                // 광고 배너
                AdBannerView()
                
                ZStack(alignment: .trailing) {
                    // 커스텀 탭바
                    CustomTabBar(selectedTab: $selectedTab)
                    
                    // + 버튼 (탭바 위, 우측)
                    FloatingAddButton()
                        .padding(.trailing, 20)
                        .padding(.bottom, 90)
                }
            }
            .ignoresSafeArea(.keyboard)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Ad Banner View (광고 배너)

struct AdBannerView: View {
    var body: some View {
        VStack(spacing: 0) {
            // 광고 콘텐츠
            ZStack {
                // 배경
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.black.opacity(0.95), .black.opacity(0.9)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                // 광고 내용 (여기에 실제 광고 SDK 연동)
                HStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#FF10F0"), Color(hex: "#00F0FF")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("광고 영역")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                        
                        Text("Google AdMob / 애플 광고 삽입 가능")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Text("AD")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(.white.opacity(0.3), lineWidth: 1)
                        )
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 60)
            
            // 상단 테두리
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#FF10F0").opacity(0.3), Color(hex: "#00F0FF").opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 0.5)
        }
    }
}

// MARK: - Custom Tab Bar (폰트 축소)

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            // 홈 탭
            TabBarButton(
                icon: "house.fill",
                title: "홈",
                isSelected: selectedTab == 0
            ) {
                withAnimation(.spring(response: 0.3)) {
                    selectedTab = 0
                }
            }
            
            // 통계 탭
            TabBarButton(
                icon: "chart.bar.fill",
                title: "통계",
                isSelected: selectedTab == 1
            ) {
                withAnimation(.spring(response: 0.3)) {
                    selectedTab = 1
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)  // 패딩 축소
        .background(
            ZStack {
                Rectangle()
                    .fill(.ultraThinMaterial)
                
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.black.opacity(0.8), .black.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
        )
        .ignoresSafeArea()
    }
}

// MARK: - Tab Bar Button (폰트 축소)

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            action()
            
            let feedback = UIImpactFeedbackGenerator(style: .medium)
            feedback.impactOccurred()
        }) {
            VStack(spacing: 4) {  // spacing 축소 6→4
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))  // 아이콘 크기 축소 24→22
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.5))
                    .frame(height: 24)  // 높이 축소 28→24
                
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))  // 폰트 축소 caption→10
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)  // 패딩 축소 8→6
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 14)  // 코너 축소 16→14
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#FF10F0").opacity(0.3), Color(hex: "#00F0FF").opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                LinearGradient(
                                    colors: [Color(hex: "#FF10F0"), Color(hex: "#00F0FF")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ).opacity(0.5),
                                lineWidth: 1
                            )
                    }
                }
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - Floating Add Button

struct FloatingAddButton: View {
    @State private var showingAddHabit = false
    @State private var scale: CGFloat = 1.0
    @State private var rotation: Double = 0
    
    var body: some View {
        Button(action: {
            showingAddHabit = true
            
            // 회전 + 바운스 애니메이션
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                scale = 1.15
                rotation += 90
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    scale = 1.0
                }
            }
            
            let feedback = UIImpactFeedbackGenerator(style: .heavy)
            feedback.impactOccurred()
        }) {
            ZStack {
                // 외곽 글로우
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "#FF10F0").opacity(0.4), .clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 50
                        )
                    )
                    .frame(width: 80, height: 80)
                    .blur(radius: 10)
                
                // 메인 버튼
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#FF10F0"), Color(hex: "#BC13FE"), Color(hex: "#00F0FF")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                
                // + 아이콘
                Image(systemName: "plus")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .rotationEffect(.degrees(rotation))
            }
            .shadow(color: Color(hex: "#FF10F0").opacity(0.6), radius: 20, x: 0, y: 10)
            .shadow(color: Color(hex: "#00F0FF").opacity(0.4), radius: 15, x: 0, y: 5)
            .scaleEffect(scale)
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingAddHabit) {
            AddHabitView()
        }
    }
}

#Preview {
    TabBarView()
        .modelContainer(for: Habit.self, inMemory: true)
}
