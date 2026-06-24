import SwiftUI

struct TodayView: View {
  @Environment(HabitStore.self) private var habitStore

  let onAddStack: () -> Void

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        TodayProgressHeader(
          completed: habitStore.completedStepsToday,
          total: habitStore.totalStepsToday,
          progress: habitStore.todayProgress
        )

        if habitStore.stacks.isEmpty {
          ContentUnavailableView(
            "還沒有習慣堆疊",
            systemImage: "square.stack.3d.up",
            description: Text("先把一個微小行動接到已經存在的日常動作後面。")
          )
          .frame(maxWidth: .infinity)
          .padding(.top, 32)
        } else {
          ForEach(habitStore.stacks) { stack in
            TodayStackCard(stack: stack)
          }
        }
      }
      .padding()
    }
    .navigationTitle("今日堆疊")
    .toolbar {
      Button(action: onAddStack) {
        Label("新增堆疊", systemImage: "plus")
      }
    }
  }
}

private struct TodayProgressHeader: View {
  let completed: Int
  let total: Int
  let progress: Double

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("今天只要前進一小步")
        .font(.title2.bold())

      Text("\(completed) / \(total) 個習慣已完成")
        .font(.subheadline)
        .foregroundStyle(.secondary)

      ProgressView(value: progress)
        .tint(.teal)
        .accessibilityLabel("今日進度")
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding()
    .background(.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
  }
}

private struct TodayStackCard: View {
  @Environment(HabitStore.self) private var habitStore

  let stack: HabitStack

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(alignment: .firstTextBaseline) {
        VStack(alignment: .leading, spacing: 4) {
          Text(stack.name)
            .font(.headline)
          Text("接在「\(stack.anchor)」之後")
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }

        Spacer()

        NavigationLink(value: Route.stack(stack.id)) {
          Image(systemName: "chevron.right")
            .font(.callout.weight(.semibold))
            .foregroundStyle(.secondary)
        }
        .accessibilityLabel("查看 \(stack.name)")
      }

      ForEach(stack.steps) { step in
        HabitCheckRow(step: step) {
          try? habitStore.checkIn(stepID: step.id)
        }
      }
    }
    .padding()
    .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: 18, style: .continuous)
        .stroke(.separator.opacity(0.5))
    }
  }
}

private struct HabitCheckRow: View {
  let step: HabitStep
  let onCheckIn: () -> Void

  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: step.isCompletedToday ? "checkmark.circle.fill" : "circle")
        .foregroundStyle(step.isCompletedToday ? .teal : .secondary)
        .font(.title3)

      VStack(alignment: .leading, spacing: 2) {
        Text(step.title)
          .font(.subheadline.weight(.semibold))
        Text("\(step.estimatedMinutes) 分鐘 · \(step.repeatHint)")
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      Spacer()

      Button(step.isCompletedToday ? "已完成" : "打卡", action: onCheckIn)
        .buttonStyle(.borderedProminent)
        .controlSize(.small)
        .disabled(step.isCompletedToday)
    }
    .accessibilityElement(children: .combine)
  }
}

#Preview {
  NavigationStack {
    TodayView(onAddStack: {})
      .environment(HabitStore.shared)
  }
}
