import SwiftUI

struct CustomRouletteListView: View {
    @EnvironmentObject var sharedState: SharedState
    @State private var showingAddSheet = false // 추가 화면을 띄울지 결정하는 변수
    
    var body: some View {
        List {
            if sharedState.customRoulettes.isEmpty {
                Text("상단 + 버튼을 눌러 나만의 룰렛을 만들어보세요")
                    .foregroundColor(.gray)
            } else {
                ForEach(sharedState.customRoulettes) { roulette in
                    // TODO: 나중에 개별 룰렛을 돌리는 화면으로 연결할 예정
                    NavigationLink(destination: CustomRouletteSpinView(roulette: roulette)) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(roulette.title)
                                    .font(.headline)
                                Text(roulette.items.joined(separator: ", "))
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .lineLimit(1)
                            }
                            .padding(.vertical, 4)
                        }
                }
                .onDelete(perform: sharedState.deleteCustomRoulette) // 스와이프 삭제
            }
        }
        .navigationTitle("내 단골 맛집 룰렛")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingAddSheet = true // 버튼 누르면 팝업 띄우기
                }) {
                    Image(systemName: "plus")
                        .fontWeight(.bold)
                }
            }
        }
        // ⭐️ 화면을 덮어씌우는 모달 팝업 띄우기
        .sheet(isPresented: $showingAddSheet) {
            AddCustomRouletteView()
        }
    }
}

#Preview {
    CustomRouletteListView()
        .environmentObject(SharedState())
}
