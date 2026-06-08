import SwiftUI

struct CustomRouletteSpinView: View {
    let roulette: CustomRoulette // 어떤 룰렛을 돌릴지 데이터를 넘겨받습니다.
    
    @EnvironmentObject var sharedState: SharedState
    @State private var rotationAngle: Double = 0
    @State private var isSpinning: Bool = false
    @State private var selectedItem: String? = nil
    
    var body: some View {
        VStack(spacing: 40) {
            // 1. 상단 정보
            VStack(spacing: 10) {
                Text(roulette.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.gray)
                
                if let winner = selectedItem {
                    Text("오늘의 선택은 [\(winner)] !")
                        .font(.system(size: 30, weight: .black))
                        .foregroundColor(.yellow)
                } else {
                    Text("무엇이 나올까요?")
                        .font(.title3)
                        .fontWeight(.semibold)
                }
            }
            .padding(.top, 20)
            
            Spacer()
            
            // 2. 룰렛 영역
            ZStack(alignment: .top) {
                Circle()
                    .fill(Color.yellow.opacity(0.1))
                    .frame(width: 320, height: 320)
                    .overlay(Circle().stroke(Color.yellow, lineWidth: 8))
                    .overlay(
                        ZStack {
                            ForEach(0..<roulette.items.count, id: \.self) { index in
                                Text(roulette.items[index])
                                    .font(.system(size: 16, weight: .bold))
                                    .offset(y: -110)
                                    .rotationEffect(.degrees(Double(index) * (360.0 / Double(roulette.items.count))))
                            }
                        }
                    )
                    .rotationEffect(.degrees(rotationAngle))
                
                // 고정 핀
                Image(systemName: "arrowtriangle.down.fill")
                    .resizable()
                    .frame(width: 30, height: 30)
                    .foregroundColor(.red)
                    .offset(y: -15)
            }
            
            Spacer()
            
            // 3. 버튼 영역
            if let winner = selectedItem {
                Button(action: {
                    sharedState.searchMenu = winner
                    sharedState.selectedTab = 2 // 지도 탭으로 이동
                }) {
                    Text("\(winner) 위치 찾기 📍")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(15)
                        .padding(.horizontal, 40)
                }
            } else {
                Button(action: spin) {
                    Text(isSpinning ? "두구두구..." : "룰렛 돌리기 🎰")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isSpinning ? Color.gray : Color.yellow)
                        .cornerRadius(15)
                        .padding(.horizontal, 40)
                }
                .disabled(isSpinning)
            }
        }
        .padding(.bottom, 40)
    }
    
    // 회전 로직
    private func spin() {
        isSpinning = true
        selectedItem = nil
        
        let randomExtra = Double.random(in: 0...360)
        let total = 360.0 * Double.random(in: 4...6) + randomExtra
        
        withAnimation(.easeOut(duration: 3.0)) {
            rotationAngle += total
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            isSpinning = false
            let count = Double(roulette.items.count)
            let degreesPerItem = 360.0 / count
            let finalAngle = (360.0 - rotationAngle.truncatingRemainder(dividingBy: 360.0)).truncatingRemainder(dividingBy: 360.0)
            let index = Int((finalAngle + (degreesPerItem / 2)).truncatingRemainder(dividingBy: 360.0) / degreesPerItem)
            
            if index < roulette.items.count {
                selectedItem = roulette.items[index]
            }
        }
    }
}
