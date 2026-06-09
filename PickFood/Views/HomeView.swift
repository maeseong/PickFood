import SwiftUI

extension Color {
    static let appBackground = Color(red: 244 / 255.0, green: 238 / 255.0, blue: 230 / 255.0)
}

struct HomeView: View {
    @EnvironmentObject var sharedState: SharedState
    @State private var stackId = UUID()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("PickFood")
                                .font(.system(size: 36, weight: .heavy, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(colors: [Color.orange, Color.yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                            
                            Text("뭐 드실 지 고민되시나요? 메뉴 선택을 도와드릴게요")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 15)
                    
                    Spacer(minLength: 10)
                    
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(colors: [Color.orange.opacity(0.8), Color.orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(width: 80, height: 80)
                                .shadow(color: .orange.opacity(0.4), radius: 10, x: 0, y: 5)
                            
                            Image(systemName: "fork.knife")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 35, height: 35)
                                .foregroundColor(.white)
                        }
                        
                        VStack(spacing: 4) {
                            Text("메뉴 추천 룰렛")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("뭐 먹을 지 결정하기 어려울 때")
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                        
                        NavigationLink(destination: WorldCupView()) {
                            Text("메뉴 추천받기")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(colors: [Color.orange.opacity(0.9), Color.orange], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(16)
                                .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 5)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 5)
                    }
                    .padding(.vertical, 24)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 15, x: 0, y: 8)
                    .padding(.horizontal, 24)
                    
                    Spacer(minLength: 16)
                    
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(colors: [Color.yellow, Color.orange.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(width: 80, height: 80)
                                .shadow(color: .yellow.opacity(0.4), radius: 10, x: 0, y: 5)
                            
                            Image(systemName: "star.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 35, height: 35)
                                .foregroundColor(.white)
                        }
                        
                        VStack(spacing: 4) {
                            Text("나만의 룰렛")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("내가 저장한 리스트 중에서 고를 때")
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                        
                        NavigationLink(destination: CustomRouletteListView()) {
                            Text("메뉴 추천받기")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(colors: [Color.yellow, Color.orange.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(16)
                                .shadow(color: .yellow.opacity(0.4), radius: 8, x: 0, y: 5)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 5)
                    }
                    .padding(.vertical, 24)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 15, x: 0, y: 8)
                    .padding(.horizontal, 24)
                    
                    Spacer(minLength: 20)
                }
            }
            .navigationBarHidden(true)
        }
        .id(stackId)
        .onChange(of: sharedState.selectedTab) { newValue in
            if newValue != 1 {
                stackId = UUID()
            }
        }
    }
}
