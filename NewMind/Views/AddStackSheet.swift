import SwiftUI

struct AddStackSheet: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(HabitStore.self) private var habitStore

  @State private var name = ""
  @State private var anchor = ""
  @State private var identityStatement = ""
  @State private var firstStepTitle = ""
  @State private var estimatedMinutes = 2

  var body: some View {
    Form {
      Section("習慣綁定") {
        TextField("堆疊名稱", text: $name)
        TextField("既有動作，例如：刷牙後", text: $anchor)
        TextField("理想身份，例如：我是重視健康的人", text: $identityStatement, axis: .vertical)
      }

      Section("第一個小行動") {
        TextField("小到不會抗拒的行動", text: $firstStepTitle)
        Stepper("大約 \(estimatedMinutes) 分鐘", value: $estimatedMinutes, in: 1...30)
      }
    }
    .navigationTitle("新增堆疊")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .cancellationAction) {
        Button("取消") {
          dismiss()
        }
      }

      ToolbarItem(placement: .confirmationAction) {
        Button("建立") {
          habitStore.addStack(
            name: name,
            anchor: anchor,
            identityStatement: identityStatement,
            firstStepTitle: firstStepTitle,
            estimatedMinutes: estimatedMinutes
          )
          dismiss()
        }
      }
    }
  }
}

#Preview {
  NavigationStack {
    AddStackSheet()
      .environment(HabitStore.shared)
  }
}
