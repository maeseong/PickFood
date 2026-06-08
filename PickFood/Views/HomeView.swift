import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            // ⭐️ ZStack을 사용해 화면 전체 배경색을 연한 회색으로 깔아줍니다.
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    // 1. 공통 타이틀 영역
                    VStack(spacing: 10) {
                        Text("뭐 먹을까?")
                            // rounded 디자인을 추가해 글꼴을 더 부드럽게 만들었습니다.
                            .font(.system(size: 38, weight: .black, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Text("오늘의 메뉴 선택을 도와드릴게요 😋")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 20)
                    
                    Spacer()
                    
                    // 2. 상단 영역 (메뉴 월드컵 카드)
                    VStack(spacing: 20) {
                        // ⭐️ 단색 대신 LinearGradient(그라데이션)를 적용해 고급스러움을 더함
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(colors: [Color.orange.opacity(0.8), Color.orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(width: 100, height: 100)
                                .shadow(color: .orange.opacity(0.4), radius: 15, x: 0, y: 8)
                            
                            Image(systemName: "fork.knife")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.white)
                        }
                        
                        // ⭐️ 카드 내부 설명 텍스트 추가
                        VStack(spacing: 6) {
                            Text("메뉴 추천 룰렛")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("메뉴를 결정하기 어려울 때")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        NavigationLink(destination: WorldCupView()) {
                            Text("메뉴 고르기 시작")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18) // 버튼을 살짝 도톰하게 변경
                                .background(
                                    LinearGradient(colors: [Color.orange.opacity(0.9), Color.orange], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(16)
                                .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 5)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    }
                    // 테두리(stroke)를 없애고 부드러운 그림자로만 카드를 구분
                    .padding(.vertical, 30)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.06), radius: 20, x: 0, y: 10)
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: 24) // 카드 사이의 간격
                    
                    // 3. 하단 영역 (내 단골 맛집 카드)
                    VStack(spacing: 20) {
                        // 그라데이션 별 아이콘
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(colors: [Color.yellow, Color.orange.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(width: 100, height: 100)
                                .shadow(color: .yellow.opacity(0.4), radius: 15, x: 0, y: 8)
                            
                            Image(systemName: "star.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 45, height: 45)
                                .foregroundColor(.white)
                        }
                        
                        // 설명 텍스트
                        VStack(spacing: 6) {
                            Text("나만의 룰렛")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("나만의 식당 리스트 중에서 고를 때")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        NavigationLink(destination: CustomRouletteListView()) {
                            Text("내 단골 맛집 룰렛")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(
                                    LinearGradient(colors: [Color.yellow, Color.orange.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(16)
                                .shadow(color: .yellow.opacity(0.4), radius: 8, x: 0, y: 5)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    }
                    .padding(.vertical, 30)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.06), radius: 20, x: 0, y: 10)
                    .padding(.horizontal, 24)
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    HomeView()
}
