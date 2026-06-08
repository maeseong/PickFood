import SwiftUI

struct ContentView: View {
    @StateObject private var sharedState = SharedState()
    
    var body: some View {
        VStack(spacing: 0) {
            
            // 1. 메인 화면 영역
            TabView(selection: $sharedState.selectedTab) {
                HomeView()
                    .tag(1)
                    .toolbar(.hidden, for: .tabBar)
                
                MapView()
                    .tag(2)
                    .toolbar(.hidden, for: .tabBar)
                
                NowCurationView()
                    .tag(3)
                    .toolbar(.hidden, for: .tabBar)
            }
            
            // 2. 가로로 꽉 차는 커스텀 탭바 적용
            customTabBar
        }
        .environmentObject(sharedState)
    }
    
    // 커스텀 탭바
    private var customTabBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color.gray.opacity(0.2))
            
            HStack(spacing: 0) {
                tabBarButton(tab: 1, icon: "house.fill", title: "홈")
                tabBarButton(tab: 2, icon: "map.fill", title: "지도")
                tabBarButton(tab: 3, icon: "clock.fill", title: "랜덤추천")
            }
            .padding(.top, 10)
            .padding(.bottom, 5)
        }
        .background(Color(UIColor.systemBackground))
    }
    
    // 탭바 버튼을 만드는 재사용 가능한 함수
    private func tabBarButton(tab: Int, icon: String, title: String) -> some View {
        Button(action: {
            sharedState.selectedTab = tab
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

#Preview {
    ContentView()
}
