import SwiftUI

struct RouletteView: View {
    let category: FoodCategory
    
    @EnvironmentObject var sharedState: SharedState
    
    @State private var rotationAngle: Double = 0
    @State private var isSpinning: Bool = false
    @State private var selectedMenu: String? = nil
    
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // 상단 안내 문구
                VStack(spacing: 12) {
                    Text("선택된 종류: \(category.rawValue)")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    if let menu = selectedMenu {
                        Text("오늘 추천 메뉴는\n[\(menu)] 입니다!")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .foregroundColor(.orange)
                            .multilineTextAlignment(.center)
                    } else {
                        Text("룰렛을 돌려\n세부 메뉴를 정하세요")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 25)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                Spacer()
                
                // 룰렛 그래픽 영역
                ZStack(alignment: .top) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 310, height: 310)
                            .shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 10)
                        
                        // category.rouletteItems를 참조
                        ForEach(0..<category.rouletteItems.count, id: \.self) { index in
                            let sliceAngle = 360.0 / Double(category.rouletteItems.count)
                            let startAngle = Double(index) * sliceAngle - 90.0 - (sliceAngle / 2)
                            let endAngle = startAngle + sliceAngle
                            
                            RouletteSlice(startAngle: .degrees(startAngle), endAngle: .degrees(endAngle))
                                .fill(sliceColor(for: index, total: category.rouletteItems.count))
                                .overlay(
                                    RouletteSlice(startAngle: .degrees(startAngle), endAngle: .degrees(endAngle))
                                        .stroke(Color.white, lineWidth: 3)
                                )
                            
                            // 데이터 창고에서 꺼내오기
                            Text(category.rouletteItems[index])
                                .font(.system(size: 18, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.2), radius: 1, x: 1, y: 1)
                                .offset(y: -100)
                                .rotationEffect(.degrees(Double(index) * sliceAngle))
                        }
                        
                        Circle()
                            .fill(Color.white)
                            .frame(width: 30, height: 30)
                            .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 2)
                    }
                    .frame(width: 300, height: 300)
                    .rotationEffect(.degrees(rotationAngle))
                    
                    Image(systemName: "arrowtriangle.down.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.red)
                        .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                        .offset(y: -25)
                }
                
                Spacer()
                
                // 하단 버튼 영역
                if let menu = selectedMenu {
                    Button(action: {
                        sharedState.searchMenu = menu
                        sharedState.selectedTab = 2
                    }) {
                        Text("주변 \(menu) 식당 찾기")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(colors: [Color.green.opacity(0.8), Color.green], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .cornerRadius(16)
                            .shadow(color: .green.opacity(0.4), radius: 10, x: 0, y: 5)
                            .padding(.horizontal, 24)
                    }
                } else {
                    Button(action: spinRoulette) {
                        Text(isSpinning ? "고르는 중..." : "룰렛 돌리기")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(colors: [isSpinning ? Color.gray.opacity(0.8) : Color.orange.opacity(0.9), isSpinning ? Color.gray : Color.orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .cornerRadius(16)
                            .shadow(color: isSpinning ? .clear : .orange.opacity(0.4), radius: 10, x: 0, y: 5)
                            .padding(.horizontal, 24)
                    }
                    .disabled(isSpinning)
                }
            }
            .padding(.bottom, 40)
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }
    
    private func sliceColor(for index: Int, total: Int) -> Color {
        if total % 2 != 0 && index == total - 1 {
            return .red.opacity(0.8)
        }
        return index % 2 == 0 ? Color.orange.opacity(0.9) : Color.yellow.opacity(0.9)
    }
    
    func spinRoulette() {
        isSpinning = true
        selectedMenu = nil
        
        let randomExtraAngle = Double.random(in: 0...360)
        let totalRotation = 360.0 * Double.random(in: 4...6) + randomExtraAngle
        
        withAnimation(.easeOut(duration: 3.5)) {
            rotationAngle += totalRotation
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            isSpinning = false
            
            // category.rouletteItems를 기반으로 계산
            let degreesPerItem = 360.0 / Double(category.rouletteItems.count)
            let normalizedAngle = (360.0 - rotationAngle.truncatingRemainder(dividingBy: 360.0)).truncatingRemainder(dividingBy: 360.0)
            let selectedIndex = Int((normalizedAngle + (degreesPerItem / 2)).truncatingRemainder(dividingBy: 360.0) / degreesPerItem)
            
            if selectedIndex >= 0 && selectedIndex < category.rouletteItems.count {
                selectedMenu = category.rouletteItems[selectedIndex]
            } else {
                selectedMenu = category.rouletteItems[0]
            }
        }
    }
}

struct RouletteSlice: Shape {
    var startAngle: Angle
    var endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        path.move(to: center)
        path.addArc(center: center, radius: rect.width / 2, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        return path
    }
}

#Preview {
    RouletteView(category: .korean)
        .environmentObject(SharedState())
}
