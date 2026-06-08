import SwiftUI
import WebKit

// 1. 네이버 지도를 앱 화면 안에 띄워줄 WebView 컴포넌트
struct NaverMapView: UIViewRepresentable {
    let searchKeyword: String
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        // 사용자가 선택한 메뉴 이름으로 검색어를 구성
        let searchQuery = searchKeyword
        let urlString = "https://m.map.naver.com/search2/search.naver?query=\(searchQuery)"
        
        if let encodedString = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: encodedString) {
            let request = URLRequest(url: url)
            uiView.load(request)
        }
    }
}

// 2. 화면 구성 뷰
struct MapView: View {
    @EnvironmentObject var sharedState: SharedState

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 기본값으로 "식당" 검색
                let keyword = sharedState.searchMenu.isEmpty ? "식당" : sharedState.searchMenu
                
                // 빈 화면 대신 무조건 지도를 띄움
                NaverMapView(searchKeyword: keyword)
                    .edgesIgnoringSafeArea(.bottom)
            }
            .navigationTitle(sharedState.searchMenu.isEmpty ? "내 주변 식당" : "주변 \(sharedState.searchMenu) 식당")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    MapView()
        .environmentObject(SharedState())
}
