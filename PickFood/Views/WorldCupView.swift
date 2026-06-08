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
    @State private var startConfetti = false
    
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            // 게임 진행 화면
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    Text("음식 종류 월드컵")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                    
                    Text(roundText)
                        .font(.headline)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.white)
                        .cornerRadius(20)
                }
                .padding(.top, 10)
                .padding(.bottom, 25)
                
                Button(action: { selectOption(option1) }) {
                    // rawValue를 사용해 "한식", "중식" 등의 글자를 추출
                    CardView(title: option1.rawValue, subtitle: "이게 더 끌린다!", gradientColors: [Color.orange.opacity(0.8), Color.orange])
                }
                .buttonStyle(CardButtonStyle())
                
                ZStack {
                    Circle().fill(Color.white).frame(width: 60, height: 60).shadow(radius: 10)
                    Text("VS").font(.system(size: 20, weight: .black)).foregroundColor(.gray)
                }
                .zIndex(1).padding(.vertical, -30)
                
                Button(action: { selectOption(option2) }) {
                    CardView(title: option2.rawValue, subtitle: "이게 더 끌린다!", gradientColors: [Color.yellow.opacity(0.9), Color.orange.opacity(0.6)])
                }
                .buttonStyle(CardButtonStyle())
                
                Spacer()
            }
            .padding(.horizontal, 24)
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
    
    // 축하 화면 디자인
    private var celebrationOverlay: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            ZStack {
                ForEach(0..<30, id: \.self) { _ in
                    let emoji = ["🎉", "✨", "🔥", "⭐️", "🍕", "🍜", "🧡", "💛"].randomElement()!
                    let size = CGFloat.random(in: 18...35)
                    let angle = Double.random(in: 0...360)
                    let distance = CGFloat.random(in: 150...350)
                    
                    Text(emoji)
                        .font(.system(size: size))
                        .offset(x: startConfetti ? (cos(angle * .pi / 180) * distance) : 0,
                                y: startConfetti ? (sin(angle * .pi / 180) * distance) : 0)
                        .opacity(startConfetti ? 0 : 1)
                        .animation(Animation.easeOut(duration: 1.8).delay(Double.random(in: 0...0.4)), value: startConfetti)
                }
            }
            .zIndex(-1)
            
            VStack(spacing: 30) {
                Text("🏆 최종 우승! 🏆")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)
                
                // rawValue로 글자만 가져옴
                Text(finalCategory.rawValue)
                    .font(.system(size: 85, weight: .black, design: .rounded))
                    .foregroundColor(.primary)
                    .scaleEffect(showCelebration ? 1.2 : 0.5)
                    .animation(.spring(response: 0.5, dampingFraction: 0.5).delay(0.2), value: showCelebration)
                
                if showNextButton {
                    VStack(spacing: 15) {
                        Text("이제 룰렛을 돌려 세부 메뉴를 정해볼까요?")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Button(action: { showRoulette = true }) {
                            Text("룰렛 돌리러 가기")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 16)
                                .background(Color.orange)
                                .cornerRadius(20)
                                .shadow(color: .orange.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.spring()) { startConfetti = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation { showNextButton = true }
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
        startConfetti = false
    }
    
    private func selectOption(_ selected: FoodCategory) {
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
    
    private var roundText: String {
        switch round {
        case 1: return "준결승 1차전 (1/3)"
        case 2: return "준결승 2차전 (2/3)"
        case 3: return "결승전 (3/3)"
        default: return ""
        }
    }
}

struct CardView: View {
    var title: String
    var subtitle: String
    var gradientColors: [Color]
    var body: some View {
        VStack(spacing: 12) {
            Text(title).font(.system(size: 50, weight: .black)).foregroundColor(.white).shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 2)
            Text(subtitle).font(.headline).foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(30)
        .shadow(color: gradientColors.last!.opacity(0.3), radius: 15, x: 0, y: 10)
    }
}

struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.95 : 1.0).animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

#Preview {
    NavigationStack { WorldCupView() }
}
