import SwiftUI
import Combine

// 커스텀 룰렛 1개의 형태를 정의하는 구조체
struct CustomRoulette: Identifiable, Codable {
    var id = UUID()
    var title: String
    var items: [String]
}

class SharedState: ObservableObject {
    @Published var selectedTab: Int = 1
    @Published var searchMenu: String = ""
    
    // 같은 탭을 다시 눌렀을 때 화면을 루트로 리셋
    @Published var homeResetID = UUID()
    @Published var curationResetID = UUID()
    
    // 기존 검색 기록
    @Published var favoriteMenus: [String] = [] {
        didSet {
            if let encoded = try? JSONEncoder().encode(favoriteMenus) {
                UserDefaults.standard.set(encoded, forKey: "FavoriteMenus")
            }
        }
    }
    
    // 사용자가 만든 커스텀 룰렛 목록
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
        
        // 커스텀 룰렛 목록 불러오기
        if let savedRoulettes = UserDefaults.standard.data(forKey: "CustomRoulettes"),
           let decodedRoulettes = try? JSONDecoder().decode([CustomRoulette].self, from: savedRoulettes) {
            self.customRoulettes = decodedRoulettes
        } else {
            // 빈 배열로 초기화
            self.customRoulettes = []
        }
    }
    
    func addFavorite(_ menu: String) {
        if !favoriteMenus.contains(menu) {
            favoriteMenus.insert(menu, at: 0)
        }
    }
    
    func removeFavorite(at offsets: IndexSet) {
        favoriteMenus.remove(atOffsets: offsets)
    }
    
    func deleteCustomRoulette(at offsets: IndexSet) {
        customRoulettes.remove(atOffsets: offsets)
    }
    
    func deleteRoulette(id: UUID) {
        customRoulettes.removeAll { $0.id == id }
    }
}
