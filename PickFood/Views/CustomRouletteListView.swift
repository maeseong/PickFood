import SwiftUI

struct CustomRouletteListView: View {
    @EnvironmentObject var sharedState: SharedState
    @State private var showingAddSheet = false
    
    // 수정 및 삭제 동작을 관리하는 상태 변수들
    @State private var editingRoulette: CustomRoulette? = nil
    @State private var rouletteToDelete: CustomRoulette? = nil
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 상단 설명 영역
                VStack(alignment: .leading, spacing: 6) {
                    Text("나만의 룰렛")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                    Text("나만의 맛집이나 메뉴로 룰렛을 만들어보세요")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 25)
                
                ScrollView {
                    VStack(spacing: 20) {
                        if sharedState.customRoulettes.isEmpty {
                            // 빈 화면 UI
                            VStack(spacing: 25) {
                                Image(systemName: "fork.knife")
                                    .font(.system(size: 70))
                                    .foregroundStyle(
                                        LinearGradient(colors: [.gray.opacity(0.3), .gray.opacity(0.1)], startPoint: .top, endPoint: .bottom)
                                    )
                                
                                Text("나만의 룰렛을 생성해보세요")
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                
                                Button(action: { showingAddSheet = true }) {
                                    Text("룰렛 만들기")
                                        .font(.system(.subheadline, design: .rounded))
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 30)
                                        .padding(.vertical, 12)
                                        .background(Color.orange)
                                        .cornerRadius(15)
                                }
                            }
                            .padding(.vertical, 80)
                        } else {
                            // 카드 리스트
                            ForEach(sharedState.customRoulettes) { roulette in
                                ZStack(alignment: .topTrailing) {
                                    NavigationLink(destination: CustomRouletteSpinView(roulette: roulette)) {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 8) {
                                                Text(roulette.title)
                                                    .font(.system(.headline, design: .rounded))
                                                    .fontWeight(.bold)
                                                    .foregroundColor(.primary)
                                                
                                                Text(roulette.items.joined(separator: ", "))
                                                    .font(.system(.subheadline, design: .rounded))
                                                    .foregroundColor(.gray)
                                                    .lineLimit(1)
                                            }
                                        }
                                        .padding(.vertical, 24)
                                        .padding(.trailing, 90)
                                        .padding(.leading, 20)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color.white)
                                        .cornerRadius(24)
                                        .shadow(color: Color.black.opacity(0.04), radius: 15, x: 0, y: 8)
                                    }
                                    
                                    // 수정 및 삭제 버튼 그룹
                                    HStack(spacing: 10) {
                                        // 수정 버튼
                                        Button(action: {
                                            editingRoulette = roulette
                                        }) {
                                            Image(systemName: "pencil")
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(.blue.opacity(0.7))
                                                .frame(width: 32, height: 32)
                                                .background(Color.blue.opacity(0.1))
                                                .clipShape(Circle())
                                        }
                                        
                                        // 삭제 버튼
                                        Button(action: {
                                            rouletteToDelete = roulette
                                            showingDeleteAlert = true
                                        }) {
                                            Image(systemName: "trash.fill")
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(.red.opacity(0.7))
                                                .frame(width: 32, height: 32)
                                                .background(Color.red.opacity(0.1))
                                                .clipShape(Circle())
                                        }
                                    }
                                    .padding(.top, 16)
                                    .padding(.trailing, 16)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("나만의 룰렛 리스트")
                    .font(.system(.headline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingAddSheet = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
            }
        }
        // 새 룰렛 만들기 시트
        .sheet(isPresented: $showingAddSheet) {
            AddCustomRouletteView()
        }
        // 기존 룰렛 수정하기 시트
        .sheet(item: $editingRoulette) { roulette in
            AddCustomRouletteView(rouletteToEdit: roulette)
        }
        // 삭제 확인 경고창
        .alert("룰렛 삭제", isPresented: $showingDeleteAlert, presenting: rouletteToDelete) { roulette in
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) {
                withAnimation(.spring()) {
                    sharedState.deleteRoulette(id: roulette.id)
                }
            }
        } message: { roulette in
            Text("'\(roulette.title)' 룰렛을 삭제할까요?")
        }
    }
}
