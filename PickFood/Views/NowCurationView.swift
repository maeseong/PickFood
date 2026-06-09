import SwiftUI

// 화면의 3가지 상태 정의
enum CurationState {
    case selecting // 버튼 고르는 화면
    case loading // 추천 중 로딩 화면
    case result // 결과 화면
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
    
    var timeRange: String {
        switch self {
        case .breakfast: return "06:00 ~ 11:00"
        case .lunch: return "11:00 ~ 16:00"
        case .dinner: return "16:00 ~ 21:00"
        case .night: return "21:00 ~ 06:00"
        case .snack: return "언제나"
        }
    }
    
    var menus: [String] {
        switch self {
        case .breakfast: return ["샌드위치", "샐러드", "토스트", "포케", "김밥", "빵"]
        case .lunch: return ["돈까스", "파스타", "짜장면", "제육볶음", "피자", "순대국", "햄버거", "포케", "샐러드", "마라탕", "갈비탕", "김밥", "냉면", "라면", "짬뽕"]
        case .dinner: return ["삼겹살", "갈비", "파스타", "치킨", "초밥", "뼈해장국", "돈까스", "김치찌개", "마라탕", "떡볶이", "짜장면", "스테이크", "햄버거", "순대국", "짬뽕"]
        case .night: return ["치킨", "닭발", "족발", "피자", "떡볶이"]
        case .snack: return ["케이크", "마카롱", "커피", "타코야끼", "빵", "쿠키", "꽈배기", "샌드위치", "토스트", "아이스크림", "핫도그"]
        }
    }
}

struct NowCurationView: View {
    @EnvironmentObject var sharedState: SharedState
    
    @State private var viewState: CurationState = .selecting
    @State private var selectedCategory: MealCategory? = nil
    @State private var recommendedMenu: String = ""
    @State private var isAnimating: Bool = false
    @State private var refreshTrigger: Bool = false
    
    let columns = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]
    
    var currentHour: Int {
        Calendar.current.component(.hour, from: Date())
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    switch viewState {
                    case .selecting:
                        selectingView
                    case .loading:
                        loadingView
                    case .result:
                        resultView
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                refreshTrigger.toggle()
                checkAndResetDailyMenus()
            }
        }
    }
    
    // 카테고리 선택 화면
    private var selectingView: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("바로추천")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                    Text("룰렛 돌리기도 귀찮으시다고요? 바로 추천해드릴게요")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.gray)
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 20)
            
            ScrollView {
                VStack(spacing: 24) {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(MealCategory.allCases, id: \.self) { category in
                            let isActive = isCategoryActive(category) && !isAlreadyRecommendedToday(category)
                            
                            Button(action: {
                                startLoading(for: category)
                            }) {
                                VStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(isActive ? category.color.opacity(0.1) : Color.gray.opacity(0.05))
                                            .frame(width: 60, height: 60)
                                        
                                        Image(systemName: category.icon)
                                            .font(.system(size: 26, weight: .bold))
                                            .foregroundColor(isActive ? category.color : .gray.opacity(0.4))
                                    }
                                    
                                    VStack(spacing: 4) {
                                        Text(category.rawValue)
                                            .font(.system(.headline, design: .rounded))
                                            .fontWeight(.bold)
                                            .foregroundColor(isActive ? .primary : .gray.opacity(0.5))
                                        
                                        Text(category.timeRange)
                                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                                            .foregroundColor(isActive ? category.color : .gray.opacity(0.4))
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                                .background(Color.white)
                                .cornerRadius(24)
                                .shadow(color: isActive ? Color.black.opacity(0.03) : .clear, radius: 10, x: 0, y: 5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(isActive ? category.color.opacity(0.2) : Color.clear, lineWidth: 1)
                                )
                            }
                            .disabled(!isActive)
                            .opacity(isActive ? 1.0 : 0.6)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .font(.footnote)
                        Text("여러 번 추천 받으면 또 다시 고민에 빠지실까봐 이를 방지하기 위해\n식사 메뉴는 시간대별로 각각 하루에 한 번씩만 추천해드려요")
                            .font(.system(.caption, design: .rounded))
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.gray.opacity(0.7))
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                }
                .padding(.bottom, 30)
            }
        }
        .id(refreshTrigger)
    }
    
    // 로딩 화면
    private var loadingView: some View {
        VStack(spacing: 30) {
            if let category = selectedCategory {
                ZStack {
                    Circle()
                        .fill(category.color.opacity(0.1))
                        .frame(width: 150, height: 150)
                        .scaleEffect(isAnimating ? 1.2 : 0.9)
                    
                    Image(systemName: category.icon)
                        .font(.system(size: 70))
                        .foregroundColor(category.color)
                        .scaleEffect(isAnimating ? 1.1 : 0.8)
                }
                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isAnimating)
                .onAppear { isAnimating = true }
                
                VStack(spacing: 8) {
                    Text("\(category.rawValue) 메뉴를")
                        .font(.system(.title3, design: .rounded))
                        .fontWeight(.bold)
                    Text("열심히 고르고 있어요")
                        .font(.system(.headline, design: .rounded))
                        .foregroundColor(.gray)
                }
                .multilineTextAlignment(.center)
            }
        }
        .frame(maxHeight: .infinity)
    }
    
    // 결과 화면
    private var resultView: some View {
        VStack(spacing: 0) {
            Spacer()
            
            if let category = selectedCategory {
                // 메인 카드 뷰
                VStack(spacing: 22) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                        Text("메뉴 추천 완료")
                    }
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(category.color)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(category.color.opacity(0.12))
                    .cornerRadius(20)
                    
                    // 글자 색상
                    Text(recommendedMenu)
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    
                    Text("지금 바로 먹으러 가볼까요?")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.gray)
                    
                    Divider()
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                    
                    HStack(spacing: 6) {
                        Image(systemName: category.icon)
                            .foregroundColor(category.color)
                        Text("\(category.rawValue)")
                            .font(.system(.caption, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 50)
                .background(Color.white)
                .cornerRadius(32)
                .shadow(color: category.color.opacity(0.15), radius: 25, x: 0, y: 12)
                .padding(.horizontal, 24)
                
                Spacer()
                
                // 하단 인터랙션 버튼 세트
                VStack(spacing: 14) {
                    Button(action: {
                        sharedState.searchMenu = recommendedMenu
                        sharedState.selectedTab = 2 // 지도 탭으로 전환
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "map.fill")
                            Text("내 주변 \(recommendedMenu) 식당 찾기")
                        }
                        .font(.system(.body, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(20)
                        .shadow(color: Color.orange.opacity(0.3), radius: 12, x: 0, y: 6)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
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
        isAnimating = false
        withAnimation(.spring()) { viewState = .loading }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            var eatenMenus = UserDefaults.standard.stringArray(forKey: "TodayEatenMenus") ?? []
            var availableMenus = category.menus.filter { !eatenMenus.contains($0) }
            if availableMenus.isEmpty { availableMenus = category.menus }
            
            let finalMenu = availableMenus.randomElement() ?? "맛집"
            recommendedMenu = finalMenu
            
            if category != .snack {
                eatenMenus.append(finalMenu)
                UserDefaults.standard.set(eatenMenus, forKey: "TodayEatenMenus")
            }
            saveRecommendationDate(for: category)
            
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                viewState = .result
            }
        }
    }
}
