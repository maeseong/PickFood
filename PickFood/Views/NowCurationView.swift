import SwiftUI

// 화면의 3가지 상태 정의
enum CurationState {
    case selecting // 버튼 고르는 화면
    case loading   // 추천 중 로딩 화면
    case result    // 결과 화면
}

// 5가지 식사 카테고리 정의
enum MealCategory: String, CaseIterable {
    case breakfast = "아침"
    case lunch = "점심"
    case dinner = "저녁"
    case night = "야식"
    case snack = "간식"
    
    var icon: String {
        switch self {
        case .breakfast: return "sun.and.horizon.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .night: return "moon.zzz.fill"
        case .snack: return "cup.and.saucer.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .breakfast: return .orange
        case .lunch: return .red
        case .dinner: return .indigo
        case .night: return .purple
        case .snack: return .brown
        }
    }
    
    // 카테고리별 시간대를 문자열로 반환하는 속성
    var timeRange: String {
        switch self {
        case .breakfast: return "(06:00~11:00)"
        case .lunch: return "(11:00~16:00)"
        case .dinner: return "(16:00~21:00)"
        case .night: return "(21:00~06:00)"
        case .snack: return "(24시간)"
        }
    }
    
    var menus: [String] {
        switch self {
        case .breakfast: return ["샌드위치", "샐러드", "토스트", "포케", "김밥", "빵"]
        case .lunch: return ["돈까스", "파스타", "짜장면", "제육볶음", "피자", "순대국", "햄버거", "포케", "샐러드", "마라탕", "갈비탕", "김밥", "냉면", "라면", "짬뽕"]
        case .dinner: return ["삼겹살", "갈비", "파스타", "치킨", "초밥", "뼈해장국", "돈까스", "김치찌개", "마라탕", "떡볶이", "짜장면", "스테이크", "햄버거", "순대국", "짬뽕"]
        case .night: return ["치킨", "닭발", "족발", "피자", "떡볶이"]
        case .snack: return ["케이크", "마카롱", "커피", "타코야끼", "꽈배기", "쿠키"]
        }
    }
}

struct NowCurationView: View {
    @EnvironmentObject var sharedState: SharedState
    
    @State private var viewState: CurationState = .selecting
    @State private var selectedCategory: MealCategory? = nil
    @State private var recommendedMenu: String = ""
    @State private var isAnimating: Bool = false
    
    // 하루 한 번 제한 체크를 위한 강제 화면 새로고침용 변수
    @State private var refreshTrigger: Bool = false
    
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var currentHour: Int {
        Calendar.current.component(.hour, from: Date())
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                switch viewState {
                case .selecting:
                    selectingView
                case .loading:
                    loadingView
                case .result:
                    resultView
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                refreshTrigger.toggle()
                checkAndResetDailyMenus()
            }
        }
    }
    
    // 1. 버튼 고르는 화면
    private var selectingView: some View {
        VStack(spacing: 30) {
            VStack(spacing: 10) {
                Text("지금 딱 이거!")
                    .font(.system(size: 32, weight: .black))
                Text("현재 시간대에 맞는 메뉴를 랜덤으로 추천해드려요")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
            .padding(.top, 40)
            
            Spacer()
            
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(MealCategory.allCases, id: \.self) { category in
                    // isActive: 시간대도 맞고 오늘 아직 안 뽑았을 때만 true
                    let isActive = isCategoryActive(category) && !isAlreadyRecommendedToday(category)
                    
                    Button(action: {
                        startLoading(for: category)
                    }) {
                        VStack(spacing: 8) {
                            Image(systemName: category.icon)
                                .font(.system(size: 40))
                            
                            Text(category.rawValue)
                                .font(.title3)
                                .fontWeight(.bold)
                            
                            Text(category.timeRange)
                                .font(.caption2)
                                .fontWeight(.medium)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 25)
                        
                        .background(isActive ? category.color.opacity(0.2) : Color.gray.opacity(0.1))
                        .foregroundColor(isActive ? category.color : .gray)
                        .cornerRadius(20)
                        .shadow(color: isActive ? category.color.opacity(0.3) : .clear, radius: 10, x: 0, y: 5)
                    }
                    .disabled(!isActive) // 시간대가 아니거나 이미 뽑았으면 비활성화
                }
            }
            .padding(.horizontal, 20)
            
            Text("⚠️ 간식을 제외한 식사 메뉴는 매 시간대별로 하루에 딱 한 번만 추천해드려요")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            Spacer()
        }
        .id(refreshTrigger)
    }
    
    // 2. 로딩 화면
    private var loadingView: some View {
        VStack(spacing: 30) {
            if let category = selectedCategory {
                Image(systemName: category.icon)
                    .font(.system(size: 80))
                    .foregroundColor(category.color)
                    .scaleEffect(isAnimating ? 1.2 : 0.8)
                    .animation(.easeInOut(duration: 0.5).repeatForever(), value: isAnimating)
                    .onAppear { isAnimating = true }
                
                Text("\(category.rawValue) 메뉴를\n열심히 고르고 있어요")
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
            }
        }
    }
    
    // 3. 결과 화면
    private var resultView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            if let category = selectedCategory {
                Text("오늘의 추천 완료")
                    .font(.title3)
                    .foregroundColor(.gray)
                
                Text(recommendedMenu)
                    .font(.system(size: 45, weight: .black))
                    .foregroundColor(category.color)
                    .padding(.vertical, 30)
                    .padding(.horizontal, 50)
                    .background(category.color.opacity(0.1))
                    .cornerRadius(25)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(category.color.opacity(0.5), lineWidth: 3)
                    )
                
                Spacer()
                
                VStack(spacing: 15) {
                    Button(action: {
                        sharedState.searchMenu = recommendedMenu
                        sharedState.selectedTab = 2
                    }) {
                        Text("주변 \(recommendedMenu) 식당 찾기")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(15)
                    }
                    
                    Button(action: {
                        withAnimation { viewState = .selecting }
                    }) {
                        Text("메뉴판으로 돌아가기 ↩︎")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(15)
                    }
                }
                .padding(.horizontal, 40)
            }
        }
        .padding(.bottom, 40)
    }
    
    // 로직 함수
    
    private func isCategoryActive(_ category: MealCategory) -> Bool {
        switch category {
        case .snack:     return true
        case .breakfast: return currentHour >= 6 && currentHour < 11
        case .lunch:     return currentHour >= 11 && currentHour < 16
        case .dinner:    return currentHour >= 16 && currentHour < 21
        case .night:     return currentHour >= 21 || currentHour < 6
        }
    }
    
    private func isAlreadyRecommendedToday(_ category: MealCategory) -> Bool {
        if category == .snack { return false }
        
        guard let lastSavedDate = UserDefaults.standard.string(forKey: "LastDate_\(category.rawValue)") else {
            return false
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: Date())
        
        return lastSavedDate == todayString
    }
    
    private func saveRecommendationDate(for category: MealCategory) {
        if category == .snack { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: Date())
        
        UserDefaults.standard.set(todayString, forKey: "LastDate_\(category.rawValue)")
        UserDefaults.standard.set(todayString, forKey: "CurrentActiveDate")
    }
    
    private func checkAndResetDailyMenus() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: Date())
        
        let lastActiveDate = UserDefaults.standard.string(forKey: "CurrentActiveDate") ?? ""
        
        if lastActiveDate != todayString {
            UserDefaults.standard.removeObject(forKey: "TodayEatenMenus")
        }
    }
    
    private func startLoading(for category: MealCategory) {
        selectedCategory = category
        withAnimation { viewState = .loading }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isAnimating = false
            
            var eatenMenus = UserDefaults.standard.stringArray(forKey: "TodayEatenMenus") ?? []
            var availableMenus = category.menus.filter { !eatenMenus.contains($0) }
            
            if availableMenus.isEmpty {
                availableMenus = category.menus
            }
            
            let finalMenu = availableMenus.randomElement() ?? "맛집"
            recommendedMenu = finalMenu
            
            if category != .snack {
                eatenMenus.append(finalMenu)
                UserDefaults.standard.set(eatenMenus, forKey: "TodayEatenMenus")
            }
            
            saveRecommendationDate(for: category)
            
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                viewState = .result
            }
        }
    }
}

#Preview {
    NowCurationView()
        .environmentObject(SharedState())
}
