import SwiftUI

struct ContentView: View {
    @StateObject private var sharedState = SharedState()
    
    // 스플래시 화면 표시 여부를 관리하는 상태 변수
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                // 앱 실행 시 가장 먼저 보여줄 스플래시 화면
                SplashScreen()
                    .transition(.opacity)
            } else {
                // 스플래시 종료 후 보여질 메인 탭바 화면
                VStack(spacing: 0) {
                    
                    // 메인 화면 영역
                    TabView(selection: $sharedState.selectedTab) {
                        HomeView()
                            .id(sharedState.homeResetID) // 탭 리셋
                            .tag(1)
                            .toolbar(.hidden, for: .tabBar)
                        
                        MapView()
                            .tag(2)
                            .toolbar(.hidden, for: .tabBar)
                        
                        NowCurationView()
                            .id(sharedState.curationResetID) // 탭 리셋
                            .tag(3)
                            .toolbar(.hidden, for: .tabBar)
                    }
                    
                    // 2. 가로로 꽉 차는 커스텀 탭바 적용
                    customTabBar
                }
                .environmentObject(sharedState)
            }
        }
        .onAppear {
            // 앱 켜지고 2.5초 후에 스플래시 화면을 숨기고 홈 화면으로 전환
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
        // 앱 전체의 테마를 라이트 모드로 강제 고정
        .preferredColorScheme(.light)
    }
    
    // 커스텀 탭바
    private var customTabBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color.gray.opacity(0.15))
            
            HStack(spacing: 0) {
                tabBarButton(tab: 1, icon: "house.fill", title: "홈")
                tabBarButton(tab: 2, icon: "map.fill", title: "지도")
                tabBarButton(tab: 3, icon: "clock.fill", title: "바로추천")
            }
            .padding(.top, 10)
            .padding(.bottom, 5)
        }
        .background(Color(UIColor.systemBackground))
    }
    
    // 탭바 버튼을 만드는 재사용 가능한 함수
    private func tabBarButton(tab: Int, icon: String, title: String) -> some View {
        Button(action: {
            // 이미 동일한 탭이 선택되어 있을 때 다시 누르면 UUID를 재생성하여 첫 화면으로 되돌림
            if sharedState.selectedTab == tab {
                withAnimation(.easeInOut) {
                    if tab == 1 { sharedState.homeResetID = UUID() }
                    if tab == 3 { sharedState.curationResetID = UUID() }
                }
            } else {
                sharedState.selectedTab = tab
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
            }
            // 현재 눌린 탭은 오렌지색, 아니면 회색으로 표시
            .foregroundColor(sharedState.selectedTab == tab ? .orange : .gray)
            // maxWidth 설정으로 3등분하여 가로로 빈틈없이 채움
            .frame(maxWidth: .infinity)
        }
    }
}
