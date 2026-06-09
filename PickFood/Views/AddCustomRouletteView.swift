import SwiftUI

struct AddCustomRouletteView: View {
    @EnvironmentObject var sharedState: SharedState
    @Environment(\.dismiss) var dismiss
    
    // 기존 룰렛을 수정할 때 넘겨받는 변수
    var rouletteToEdit: CustomRoulette?
    
    @State private var title: String = ""
    @State private var newItem: String = ""
    @State private var items: [String] = ["", ""]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 상단 설명 영역
                    VStack(alignment: .leading, spacing: 6) {
                        // 수정 모드인지 새 생성 모드인지 텍스트 구분
                        Text(rouletteToEdit == nil ? "새 룰렛 만들기" : "룰렛 수정하기")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(colors: [.orange, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                        Text("나만의 룰렛을 만들어보세요.")
                            .font(.system(.subheadline, design: .rounded))
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                    
                    ScrollView {
                        VStack(spacing: 30) {
                            // 룰렛 제목 입력 섹션
                            VStack(alignment: .leading, spacing: 12) {
                                Label("룰렛 제목", systemImage: "pencil.and.outline")
                                    .font(.system(.subheadline, design: .rounded))
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                                
                                TextField("예: 학교 앞 맛집", text: $title)
                                    .font(.system(.body, design: .rounded))
                                    .padding(.vertical, 16)
                                    .padding(.horizontal, 20)
                                    .background(Color.white)
                                    .cornerRadius(18)
                                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
                            }
                            .padding(.horizontal, 24)
                            
                            // 식당 리스트 입력 섹션
                            VStack(alignment: .leading, spacing: 12) {
                                Label("룰렛 리스트 (최소 2개 이상)", systemImage: "list.bullet.rectangle.portrait")
                                    .font(.system(.subheadline, design: .rounded))
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                                
                                // 동적 입력 칸 리스트
                                VStack(spacing: 15) {
                                    ForEach(0..<items.count, id: \.self) { index in
                                        HStack {
                                            TextField("메뉴/식당 이름과 간략한 위치도 함께 적어주세요", text: $items[index], axis: .vertical)
                                                .font(.system(.body, design: .rounded))
                                                .lineLimit(1...2)
                                                .padding(.vertical, 16)
                                                .padding(.horizontal, 20)
                                                .background(Color.white)
                                                .cornerRadius(18)
                                            
                                            // 3개 이상일 때만 삭제 버튼 표시
                                            if items.count > 2 {
                                                Button(action: { items.remove(at: index) }) {
                                                    Image(systemName: "minus.circle.fill")
                                                        .font(.title3)
                                                        .foregroundColor(.red.opacity(0.8))
                                                }
                                            }
                                        }
                                        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
                                    }
                                }
                                
                                // 항목 추가 버튼
                                Button(action: { items.append("") }) {
                                    Label("추가하기", systemImage: "plus.circle")
                                        .font(.system(.callout, design: .rounded))
                                        .fontWeight(.bold)
                                        .foregroundColor(.orange)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 12)
                                        .background(Color.orange.opacity(0.1))
                                        .cornerRadius(15)
                                }
                                .padding(.top, 10)
                                .frame(maxWidth: .infinity, alignment: .center)
                            }
                            .padding(.horizontal, 24)
                        }
                        .padding(.top, 10)
                        .padding(.bottom, 40)
                    }
                    
                    // 하단 저장 버튼 영역
                    VStack {
                        Divider()
                            .background(Color.black.opacity(0.05))
                        
                        Button(action: saveRoulette) {
                            Text(rouletteToEdit == nil ? "저 장" : "완 료")
                                .font(.system(.title3, design: .rounded))
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(
                                    LinearGradient(colors: isSaveDisabled ? [.gray.opacity(0.6)] : [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(20)
                                .shadow(color: isSaveDisabled ? .clear : .orange.opacity(0.3), radius: 15, x: 0, y: 8)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 15)
                        .padding(.bottom, 10)
                        .disabled(isSaveDisabled)
                    }
                    .background(Color.appBackground)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(rouletteToEdit == nil ? "새 룰렛 만들기" : "룰렛 수정하기")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                        .font(.system(.body, design: .rounded))
                        .fontWeight(.medium)
                        .foregroundColor(.gray)
                }
            }
            // 화면이 나타날 때 기존 데이터가 있다면 채워넣기
            .onAppear {
                if let existing = rouletteToEdit {
                    self.title = existing.title
                    self.items = existing.items
                }
            }
        }
    }
    
    // 저장 버튼 활성화 조건
    private var isSaveDisabled: Bool {
        let validItems = items.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return title.trimmingCharacters(in: .whitespaces).isEmpty || validItems.count < 2
    }
    
    // 저장 및 업데이트 분기 로직
    private func saveRoulette() {
        let validItems = items.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                             .map { $0.trimmingCharacters(in: .whitespaces) }
        let newTitle = title.trimmingCharacters(in: .whitespaces)
        
        if let existing = rouletteToEdit {
            // 수정 모드: 기존 룰렛을 찾아서 값 업데이트
            if let index = sharedState.customRoulettes.firstIndex(where: { $0.id == existing.id }) {
                sharedState.customRoulettes[index].title = newTitle
                sharedState.customRoulettes[index].items = validItems
            }
        } else {
            // 새 룰렛 생성 모드
            let newRoulette = CustomRoulette(title: newTitle, items: validItems)
            sharedState.customRoulettes.append(newRoulette)
        }
        
        dismiss()
    }
}
