import SwiftUI

struct CustomRouletteSpinView: View {
    let roulette: CustomRoulette
    
    // SharedState 연결
    @EnvironmentObject var sharedState: SharedState
    @State private var rotationAngle: Double = 0
    @State private var isSpinning: Bool = false
    @State private var selectedItem: String? = nil
    
    // 룰렛 조각 색상
    let rouletteColors: [Color] = [
        Color(red: 1.0, green: 0.5, blue: 0.4),
        Color(red: 1.0, green: 0.8, blue: 0.4),
        Color(red: 1.0, green: 0.6, blue: 0.5)
    ]
    
    var body: some View {
        ZStack {
            // 전체 배경색
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 상단 정보창 디자인
                VStack(spacing: 12) {
                    Text(roulette.title)
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                    
                    if let winner = selectedItem {
                        Text("결과는\n \(winner)입니다")
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                            .foregroundColor(.orange)
                            .multilineTextAlignment(.center)
                    } else {
                        Text("바로 룰렛을 돌려보세요")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
                .background(Color.white)
                .cornerRadius(25)
                .shadow(color: Color.black.opacity(0.04), radius: 15, x: 0, y: 5)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                Spacer()
                
                // 룰렛 그래픽 영역
                ZStack(alignment: .top) {
                    ZStack {
                        // 룰렛 배경 원
                        Circle()
                            .fill(Color.white)
                            .frame(width: 335, height: 335)
                            .shadow(color: Color.black.opacity(0.12), radius: 20, x: 0, y: 10)
                        
                        // 조각 구현
                        ForEach(0..<roulette.items.count, id: \.self) { index in
                            let sliceAngle = 360.0 / Double(roulette.items.count)
                            let startAngle = Double(index) * sliceAngle - 90.0 - (sliceAngle / 2)
                            let endAngle = startAngle + sliceAngle
                            
                            // 조각별 그라데이션
                            let baseColor = rouletteColors[index % rouletteColors.count]
                            let sliceGradient = RadialGradient(
                                colors: [baseColor.opacity(0.8), baseColor],
                                center: .center,
                                startRadius: 0,
                                endRadius: 160
                            )
                            
                            // 조각 도형
                            RouletteSliceShape(startAngle: .degrees(startAngle), endAngle: .degrees(endAngle))
                                .fill(sliceGradient)
                                .overlay(
                                    RouletteSliceShape(startAngle: .degrees(startAngle), endAngle: .degrees(endAngle))
                                        .stroke(Color.white, lineWidth: 2)
                                )
                            
                            // 글자 침범 방지 로직: 항목 개수가 2개 이하일 때는 충분히 넓게, 3개 이상일 때는 삼각함수를 이용해 조각 너비에 맞게 제한
                            let safeWidth = roulette.items.count <= 2 ? 220.0 : (2 * 115.0 * tan((sliceAngle / 2) * .pi / 180)) - 15
                            
                            // 폰트
                            Text(roulette.items[index])
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .lineLimit(1) // 1줄로 고정
                                .minimumScaleFactor(0.4) // 공간이 부족하면 글자 크기를 원래의 40%까지 자동 축소
                                .truncationMode(.tail) // 넘치면 끝을 ...으로 처리
                                .frame(width: safeWidth) // 안전 너비 적용
                                .shadow(color: .black.opacity(0.15), radius: 1, x: 1, y: 1)
                                .offset(y: -115)
                                .rotationEffect(.degrees(Double(index) * sliceAngle))
                        }
                        
                        // 중앙 원 디자인
                        Circle()
                            .fill(LinearGradient(colors: [Color.white, Color(red: 0.9, green: 0.9, blue: 0.9)], startPoint: .top, endPoint: .bottom))
                            .frame(width: 35, height: 35)
                            .shadow(color: Color.black.opacity(0.15), radius: 5, x: 0, y: 3)
                    }
                    .frame(width: 320, height: 320)
                    .rotationEffect(.degrees(rotationAngle))
                    
                    Image(systemName: "arrowtriangle.down.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.red)
                        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 3)
                        .offset(y: -28)
                }
                
                Spacer()
                
                // 하단 버튼 영역
                if let menu = selectedItem {
                    Button(action: {
                        sharedState.searchMenu = menu
                        sharedState.selectedTab = 2
                    }) {
                        Text("\(menu) 식당 찾기")
                            .font(.system(.title3, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(colors: [Color(red: 0.2, green: 0.8, blue: 0.5), Color(red: 0.1, green: 0.7, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .cornerRadius(20)
                            .shadow(color: Color(red: 0.1, green: 0.7, blue: 0.4).opacity(0.3), radius: 10, x: 0, y: 5)
                            .padding(.horizontal, 24)
                    }
                } else {
                    Button(action: spin) {
                        Text(isSpinning ? "메뉴 추천 중..." : "룰렛 돌리기")
                            .font(.system(.title3, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(colors: [isSpinning ? .gray : .orange, isSpinning ? .gray : .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .cornerRadius(20)
                            .shadow(color: isSpinning ? .clear : .orange.opacity(0.3), radius: 10, x: 0, y: 5)
                            .padding(.horizontal, 24)
                    }
                    .disabled(isSpinning)
                }
            }
            .padding(.bottom, 30)
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        // 툴바 디자인
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("나만의 룰렛")
                    .font(.system(.headline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
        }
    }
    
    private func spin() {
        isSpinning = true
        selectedItem = nil
        
        let randomExtraAngle = Double.random(in: 0...360)
        // 룰렛 회전
        let totalRotation = 360.0 * Double.random(in: 6...9) + randomExtraAngle
        
        withAnimation(.easeOut(duration: 4.0)) {
            rotationAngle += totalRotation
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            isSpinning = false
            
            // roulette.items를 기반으로 계산
            let degreesPerItem = 360.0 / Double(roulette.items.count)
            let normalizedAngle = (360.0 - rotationAngle.truncatingRemainder(dividingBy: 360.0)).truncatingRemainder(dividingBy: 360.0)
            let selectedIndex = Int((normalizedAngle + (degreesPerItem / 2)).truncatingRemainder(dividingBy: 360.0) / degreesPerItem)
            
            if selectedIndex >= 0 && selectedIndex < roulette.items.count {
                selectedItem = roulette.items[selectedIndex]
            } else {
                selectedItem = roulette.items[0]
            }
        }
    }
}

// 룰렛 도형 그리기 도구
struct RouletteSliceShape: Shape {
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
