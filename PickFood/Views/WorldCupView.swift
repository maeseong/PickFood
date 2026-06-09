import SwiftUI

struct WorldCupView: View {
    // FoodData.swift의 카테고리들을 가져옴
    @State private var categories: [FoodCategory] = FoodCategory.allCases
    @State private var round = 1
    @State private var finalists: [FoodCategory] = []
    
    // 화면에 보여질 옵션
    @State private var option1: FoodCategory = .korean
    @State private var option2: FoodCategory = .chinese
    
    // 최종 우승 관련 상태
    @State private var finalCategory: FoodCategory = .korean
    @State private var showCelebration = false
    @State private var showRoulette = false
    @State private var showNextButton = false
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            // 게임 진행 화면
            VStack(spacing: 0) {
                Spacer(minLength: 10)
                
                VStack(spacing: 8) {
                    Text("더 땡기는 음식 종류는?")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(roundText)
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(20)
                }
                .padding(.bottom, 25)
                
                // 카드 뷰
                Button(action: { selectOption(option1) }) {
                    CardView(category: option1)
                }
                .buttonStyle(CardButtonStyle())
                
                // VS 영역
                ZStack {
                    Capsule()
                        .fill(Color.white)
                        .frame(width: 80, height: 45)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                    
                    HStack(spacing: 4) {
                        Text("V")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundColor(.orange)
                        Text("S")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                }
                .zIndex(1).padding(.vertical, -25)
                
                Button(action: { selectOption(option2) }) {
                    CardView(category: option2)
                }
                .buttonStyle(CardButtonStyle())
                
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 20)
            .opacity(showCelebration ? 0 : 1)
            
            // 우승 축하 레이어
            if showCelebration {
                celebrationOverlay
            }
            
            // 룰렛 이동용 네비게이션 링크
            NavigationLink(
                destination: RouletteView(category: finalCategory),
                isActive: $showRoulette,
                label: { EmptyView() }
            )
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { setupGame() }
    }
    
    // 축하 화면
    private var celebrationOverlay: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            // 폭죽
            ZStack {
                ForEach(0..<40, id: \.self) { _ in
                    ConfettiParticle()
                }
            }
            
            VStack(spacing: 0) {
                Spacer(minLength: 10)

                VStack(spacing: 40) {
                    // 우승 카드 디자인
                    VStack(spacing: 20) {
                        Text("지금 가장 땡기는 음식 종류는")
                            .font(.system(.title3, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                        
                        // 우승 메뉴 텍스트
                        Text(finalCategory.rawValue)
                            .font(.system(size: 100, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .scaleEffect(showCelebration ? 1.0 : 0.5)
                            .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.3), value: showCelebration)
                    }
                    .padding(.vertical, 50)
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .cornerRadius(30)
                    .shadow(color: Color.black.opacity(0.05), radius: 20, x: 0, y: 10)
                    .padding(.horizontal, 24)
                    
                    if showNextButton {
                        VStack(spacing: 20) {
                            Text("이제 메뉴를 정해볼까요?")
                                .font(.system(.headline, design: .rounded))
                                .foregroundColor(.gray)
                            
                            Button(action: { showRoulette = true }) {
                                Text("룰렛 돌리기 →")
                                    .font(.system(.title3, design: .rounded))
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                                    .background(
                                        LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .cornerRadius(20)
                                    .shadow(color: .orange.opacity(0.4), radius: 15, x: 0, y: 8)
                            }
                            .padding(.horizontal, 40)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
                
                Spacer(minLength: 50)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring()) { showNextButton = true }
            }
        }
    }
    
    private func setupGame() {
        categories.shuffle()
        round = 1
        finalists.removeAll()
        option1 = categories[0]
        option2 = categories[1]
        showCelebration = false
        showNextButton = false
    }
    
    private func selectOption(_ selected: FoodCategory) {
        withAnimation(.easeInOut(duration: 0.3)) {
            if round == 1 {
                finalists.append(selected)
                option1 = categories[2]
                option2 = categories[3]
                round = 2
            } else if round == 2 {
                finalists.append(selected)
                option1 = finalists[0]
                option2 = finalists[1]
                round = 3
            } else if round == 3 {
                finalCategory = selected
                showCelebration = true
            }
        }
    }
    
    private var roundText: String {
        switch round {
        case 1: return "준결승 1차전"
        case 2: return "준결승 2차전"
        case 3: return "결승전"
        default: return ""
        }
    }
}

// 폭죽
struct ConfettiParticle: View {
    @State private var isAnimating = false
    
    let emoji = ["🎉", "✨", "🌟", "⭐", "🍕", "🍜", "🍣", "🍦", "🧡", "💛"].randomElement()!
    let size = CGFloat.random(in: 15...35)
    let angle = Double.random(in: 0...360)
    let distance = CGFloat.random(in: 100...400)
    let delay = Double.random(in: 0...0.5)
    
    var body: some View {
        Text(emoji)
            .font(.system(size: size))
            .offset(x: isAnimating ? (cos(angle * .pi / 180) * distance) : 0,
                    y: isAnimating ? (sin(angle * .pi / 180) * distance) : 0)
            .opacity(isAnimating ? 0 : 1)
            .rotationEffect(.degrees(isAnimating ? angle * 2 : 0))
            .onAppear {
                withAnimation(Animation.easeOut(duration: 2.0).delay(delay)) {
                    isAnimating = true
                }
            }
    }
}

// 월드컵 카드
struct CardView: View {
    let category: FoodCategory
    
    private var categoryInfo: (emoji: String, colors: [Color]) {
        switch category.rawValue {
        case "한식": return ("🍚", [Color(red: 1.0, green: 0.4, blue: 0.3), Color(red: 1.0, green: 0.6, blue: 0.3)])
        case "중식": return ("🍜", [Color(red: 0.9, green: 0.2, blue: 0.2), Color(red: 1.0, green: 0.4, blue: 0.4)])
        case "일식": return ("🍣", [Color(red: 0.3, green: 0.7, blue: 1.0), Color(red: 0.5, green: 0.8, blue: 1.0)])
        case "양식": return ("🍕", [Color(red: 0.3, green: 0.8, blue: 0.5), Color(red: 0.5, green: 0.9, blue: 0.6)])
        case "카페": return ("☕", [Color(red: 0.6, green: 0.4, blue: 0.3), Color(red: 0.7, green: 0.5, blue: 0.4)])
        default: return ("🍴", [.orange, .yellow])
        }
    }
    
    var body: some View {
        ZStack {
            LinearGradient(colors: categoryInfo.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .cornerRadius(25)
            
            Text(categoryInfo.emoji)
                .font(.system(size: 150))
                .opacity(0.1)
                .offset(x: 50, y: 30)
                .clipped()
            
            VStack(spacing: 15) {
                Text(categoryInfo.emoji)
                    .font(.system(size: 60))
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
                
                VStack(spacing: 5) {
                    Text(category.rawValue)
                        .font(.system(size: 44, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("이게 더 땡긴다")
                        .font(.system(.callout, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .padding(.vertical, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cornerRadius(25)
        .shadow(color: categoryInfo.colors.first!.opacity(0.3), radius: 15, x: 0, y: 8)
    }
}

struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}
