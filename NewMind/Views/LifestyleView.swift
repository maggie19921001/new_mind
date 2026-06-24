import SwiftUI

struct LifestyleView: View {
  @Environment(HabitStore.self) private var habitStore

  let onAddStack: () -> Void

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        VStack(alignment: .leading, spacing: 8) {
          Text("理想生活不是一次改完")
            .font(.title2.bold())
          Text("每個堆疊都是一個身份提示：我正在成為什麼樣的人。")
            .foregroundStyle(.secondary)
        }

        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
          StatTile(title: "習慣堆疊", value: "\(habitStore.stacks.count)")
          StatTile(title: "今日完成", value: "\(habitStore.completedStepsToday)")
        }

        ForEach(habitStore.stacks) { stack in
          IdentityCard(stack: stack)
        }
      }
      .padding()
    }
    .navigationTitle("生活")
    .toolbar {
      Button(action: onAddStack) {
        Label("新增堆疊", systemImage: "plus")
      }
    }
  }
}

private struct StatTile: View {
  let title: String
  let value: String

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(value)
        .font(.title.bold())
      Text(title)
        .font(.caption)
        .foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding()
    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
  }
}

private struct IdentityCard: View {
  let stack: HabitStack

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Label(stack.name, systemImage: "sparkle")
        .font(.headline)

      Text(stack.identityStatement)
        .font(.body)

      Text("錨點：\(stack.anchor)")
        .font(.caption)
        .foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding()
    .background(.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: 18, style: .continuous)
        .stroke(.separator.opacity(0.5))
    }
  }
}

#Preview {
  NavigationStack {
    LifestyleView(onAddStack: {})
      .environment(HabitStore.shared)
  }
}
