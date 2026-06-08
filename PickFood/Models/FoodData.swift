import Foundation

// 음식 카테고리를 정의합니다.
enum FoodCategory: String, CaseIterable {
    case korean = "한식"
    case chinese = "중식"
    case japanese = "일식"
    case western = "양식"
    
    // 카테고리별 대표 메뉴들 (룰렛에서 사용 예정)
    var rouletteItems: [String] {
        switch self {
        case .korean: return ["찌개", "고기", "분식", "국수", "국밥", "백반"]
        case .chinese: return ["짜장면", "짬뽕", "탕수육", "마라탕", "볶음밥", "만두"]
        case .japanese: return ["초밥", "일식돈까스", "라멘", "우동", "일식덮밥", "소바"]
        case .western: return ["파스타", "피자", "샌드위치", "햄버거", "양식돈까스", "샐러드"]
        }
    }
}
