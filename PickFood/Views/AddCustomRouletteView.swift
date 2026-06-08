import SwiftUI

struct AddCustomRouletteView: View {
    @EnvironmentObject var sharedState: SharedState
    @Environment(\.dismiss) var dismiss // 화면을 닫기 위한 기능
    
    @State private var title: String = ""
    @State private var newItem: String = ""
    @State private var items: [String] = []
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("룰렛 제목")) {
                    TextField("예: 학교 앞 맛집", text: $title)
                }
                
                Section(header: Text("식당 리스트 (최소 2개 이상)")) {
                    // 식당 입력 칸 + 추가 버튼
                    HStack {
                        TextField("식당 이름 입력", text: $newItem)
                            .onSubmit { // 키보드 엔터 쳤을 때도 추가되게 함
                                addNewItem()
                            }
                        
                        Button(action: addNewItem) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                                .font(.title3)
                        }
                    }
                    
                    // 추가된 식당 목록 (스와이프 삭제 가능)
                    ForEach(items, id: \.self) { item in
                        Text(item)
                    }
                    .onDelete { indexSet in
                        items.remove(atOffsets: indexSet)
                    }
                }
            }
            .navigationTitle("새 룰렛 만들기")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        let newRoulette = CustomRoulette(title: title, items: items)
                        sharedState.customRoulettes.append(newRoulette)
                        dismiss()
                    }
                    // 제목이 비어있거나, 항목이 2개 미만이면 저장 버튼 비활성화
                    .disabled(title.isEmpty || items.count < 2)
                }
            }
        }
    }
    
    // 식당 이름 추가 로직
    private func addNewItem() {
        let trimmedItem = newItem.trimmingCharacters(in: .whitespaces)
        if !trimmedItem.isEmpty && !items.contains(trimmedItem) {
            items.append(trimmedItem)
            newItem = "" // 입력창 초기화
        }
    }
}

#Preview {
    AddCustomRouletteView()
        .environmentObject(SharedState())
}
