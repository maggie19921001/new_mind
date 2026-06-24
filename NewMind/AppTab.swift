import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
  case today
  case stacks
  case lifestyle

  var id: String { rawValue }

  var title: String {
    switch self {
    case .today:
      "今日"
    case .stacks:
      "堆疊"
    case .lifestyle:
      "生活"
    }
  }

  var symbolName: String {
    switch self {
    case .today:
      "checklist"
    case .stacks:
      "square.stack.3d.up"
    case .lifestyle:
      "sparkles"
    }
  }

  @ViewBuilder
  var label: some View {
    Label(title, systemImage: symbolName)
  }
}

enum Route: Hashable {
  case stack(UUID)
}

enum SheetDestination: Identifiable, Hashable {
  case addStack

  var id: String {
    switch self {
    case .addStack:
      "addStack"
    }
  }
}
