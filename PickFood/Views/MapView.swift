import SwiftUI
import WebKit
import CoreLocation
import Combine

// 사용자의 실시간 현재 위치 권한 및 좌표 보관
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var userLocation: CLLocation?
    // 위치를 찾는 중인지 확인하는 상태 변수
    @Published var isFetching: Bool = true
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
    }
    
    // 권한 상태가 변경될 때 호출되는 로직
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            // 권한이 허용되면 위치 찾기 시작
            manager.startUpdatingLocation()
        case .denied, .restricted:
            // 권한이 거부되면 무한 로딩에 빠지지 않고 즉시 지도를 띄움
            self.isFetching = false
        case .notDetermined:
            // 사용자가 선택하기 전까지 대기
            break
        @unknown default:
            self.isFetching = false
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        self.userLocation = location
        // 위치를 찾으면 로딩 상태를 끝내고 추적을 멈춤
        self.isFetching = false
        manager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("위치 정보를 가져오는데 실패했습니다: \(error.localizedDescription)")
        self.isFetching = false
    }
}

struct NaverMapView: UIViewRepresentable {
    let searchKeyword: String
    let coordinate: CLLocationCoordinate2D?
    
    // 중복 로딩 방지
    class Coordinator: NSObject {
        var lastLoadedURL: String?
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let searchQuery = searchKeyword
        var urlString = "https://m.map.naver.com/search2/search.naver?query=\(searchQuery)"
        
        // 현재 사용자 위치 좌표가 존재한다면 URL 파라미터에 추가
        if let coord = coordinate {
            urlString += "&lat=\(coord.latitude)&lng=\(coord.longitude)&sm=me"
        }
        
        if let encodedString = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: encodedString) {
            
            // 이전에 요청한 주소와 현재 요청하려는 주소가 다를 때만 로드
            if context.coordinator.lastLoadedURL != url.absoluteString {
                context.coordinator.lastLoadedURL = url.absoluteString
                let request = URLRequest(url: url)
                uiView.load(request)
            }
        }
    }
}

struct MapView: View {
    @EnvironmentObject var sharedState: SharedState
    @StateObject private var locationManager = LocationManager()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 위치를 찾는 중일 때는 로딩 화면을 표시하고, 웹뷰 렌더링을 차단
                if locationManager.isFetching {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.orange)
                        
                        Text("사용자의 현재 위치를 찾고 있습니다...")
                            .font(.system(.subheadline, design: .rounded))
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(UIColor.systemBackground))
                } else {
                    // 위치 수신이 완료된 후에만 지도를 그림
                    let keyword = sharedState.searchMenu.isEmpty ? "식당" : sharedState.searchMenu
                    
                    NaverMapView(
                        searchKeyword: keyword,
                        coordinate: locationManager.userLocation?.coordinate
                    )
                    .edgesIgnoringSafeArea(.bottom)
                }
            }
            .navigationTitle(sharedState.searchMenu.isEmpty ? "내 주변 식당" : "주변 \(sharedState.searchMenu) 식당")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
