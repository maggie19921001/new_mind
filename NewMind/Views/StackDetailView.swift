import SwiftUI

struct StackDetailView: View {
  @Environment(HabitStore.self) private var habitStore

  let stackID: UUID

  var body: some View {
    Group {
      if let stack = habitStore.stack(with: stackID) {
        List {
          Section {
            VStack(alignment: .leading, spacing: 10) {
              Text(stack.identityStatement)
                .font(.headline)

              Label("接在「\(stack.anchor)」之後", systemImage: "link")
                .font(.subheadline)
                .foregroundStyle(.secondary)

              ProgressView(value: stack.progressToday)
                .tint(.teal)
            }
            .padding(.vertical, 6)
          }

          Section("今天的步驟") {
            ForEach(stack.steps) { step in
              StepDetailRow(step: step) {
                try? habitStore.checkIn(stepID: step.id)
              }
            }
          }
        }
        .navigationTitle(stack.name)
      } else {
        ContentUnavailableView(
          "找不到堆疊",
          systemImage: "questionmark.folder",
          description: Text("這個堆疊可能已經不存在。")
        )
      }
    }
  }
}

private struct StepDetailRow: View {
  let step: HabitStep
  let onCheckIn: () -> Void

  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: step.isCompletedToday ? "checkmark.circle.fill" : "circle")
        .font(.title3)
        .foregroundStyle(step.isCompletedToday ? .teal : .secondary)

      VStack(alignment: .leading, spacing: 4) {
        Text(step.title)
          .font(.body.weight(.semibold))
        Text("提示：\(step.cue)")
          .font(.caption)
          .foregroundStyle(.secondary)
        Text("連續 \(step.streak()) 天")
          .font(.caption2)
          .foregroundStyle(.secondary)
      }

      Spacer()

      Button(step.isCompletedToday ? "完成" : "打卡", action: onCheckIn)
        .buttonStyle(.borderedProminent)
        .controlSize(.small)
        .disabled(step.isCompletedToday)
    }
    .padding(.vertical, 4)
  }
}

#Preview {
  NavigationStack {
    StackDetailView(stackID: HabitStore.shared.stacks[0].id)
      .environment(HabitStore.shared)
  }
}
