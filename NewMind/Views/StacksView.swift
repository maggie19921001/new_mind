import SwiftUI

struct StacksView: View {
  @Environment(HabitStore.self) private var habitStore

  let onAddStack: () -> Void

  var body: some View {
    List {
      Section {
        ForEach(habitStore.stacks) { stack in
          NavigationLink(value: Route.stack(stack.id)) {
            StackListRow(stack: stack)
          }
        }
      } header: {
        Text("習慣綁定")
      } footer: {
        Text("把新習慣接在穩定的舊動作後面，讓開始變得更容易。")
      }
    }
    .navigationTitle("堆疊")
    .toolbar {
      Button(action: onAddStack) {
        Label("新增堆疊", systemImage: "plus")
      }
    }
  }
}

private struct StackListRow: View {
  let stack: HabitStack

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Text(stack.name)
          .font(.headline)
        Spacer()
        Text("\(stack.completedCountToday)/\(stack.steps.count)")
          .font(.caption.weight(.semibold))
          .foregroundStyle(.secondary)
      }

      Text(stack.identityStatement)
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .lineLimit(2)

      ProgressView(value: stack.progressToday)
        .tint(.teal)
    }
    .padding(.vertical, 6)
  }
}

#Preview {
  NavigationStack {
    StacksView(onAddStack: {})
      .environment(HabitStore.shared)
  }
}
