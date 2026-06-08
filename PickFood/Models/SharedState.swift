import SwiftUI
import Combine

// 1. 커스텀 룰렛 1개의 형태를 정의하는 구조체
struct CustomRoulette: Identifiable, Codable {
    var id = UUID()
    var title: String
    var items: [String]
}

class SharedState: ObservableObject {
    @Published var selectedTab: Int = 1
    @Published var searchMenu: String = ""
    
    // 기존 검색 기록
    @Published var favoriteMenus: [String] = [] {
        didSet {
            if let encoded = try? JSONEncoder().encode(favoriteMenus) {
                UserDefaults.standard.set(encoded, forKey: "FavoriteMenus")
            }
        }
    }
    
    // ⭐️ 추가됨: 사용자가 만든 커스텀 룰렛 목록
    @Published var customRoulettes: [CustomRoulette] = [] {
        didSet {
            if let encoded = try? JSONEncoder().encode(customRoulettes) {
                UserDefaults.standard.set(encoded, forKey: "CustomRoulettes")
            }
        }
    }
    
    init() {
        // 기존 검색 기록 불러오기
        if let savedData = UserDefaults.standard.data(forKey: "FavoriteMenus"),
           let decoded = try? JSONDecoder().decode([String].self, from: savedData) {
            self.favoriteMenus = decoded
        }
        
        // ⭐️ 커스텀 룰렛 목록 불러오기
        if let savedRoulettes = UserDefaults.standard.data(forKey: "CustomRoulettes"),
           let decodedRoulettes = try? JSONDecoder().decode([CustomRoulette].self, from: savedRoulettes) {
            self.customRoulettes = decodedRoulettes
        } else {
            // 처음 켰을 때 예시 데이터 제공
            self.customRoulettes = [
                CustomRoulette(title: "회사 근처 점심", items: ["김밥천국", "국밥집", "중국집", "편의점"])
            ]
        }
    }
    
    // 기존 함수들 유지
    func addFavorite(_ menu: String) {
        if !favoriteMenus.contains(menu) {
            favoriteMenus.insert(menu, at: 0)
        }
    }
    
    func removeFavorite(at offsets: IndexSet) {
        favoriteMenus.remove(atOffsets: offsets)
    }
    
    // ⭐️ 커스텀 룰렛 삭제 함수
    func deleteCustomRoulette(at offsets: IndexSet) {
        customRoulettes.remove(atOffsets: offsets)
    }
}
