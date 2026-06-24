import SwiftUI

@MainActor
struct AppView: View {
  @Environment(AppIntentRouter.self) private var intentRouter

  @State private var selectedTab: AppTab = .today
  @State private var todayPath: [Route] = []
  @State private var stacksPath: [Route] = []
  @State private var lifestylePath: [Route] = []
  @State private var presentedSheet: SheetDestination?

  var body: some View {
    TabView(selection: $selectedTab) {
      tab(.today) {
        TodayView(onAddStack: { presentedSheet = .addStack })
      }

      tab(.stacks) {
        StacksView(onAddStack: { presentedSheet = .addStack })
      }

      tab(.lifestyle) {
        LifestyleView(onAddStack: { presentedSheet = .addStack })
      }
    }
    .tint(.teal)
    .sheet(item: $presentedSheet) { destination in
      switch destination {
      case .addStack:
        NavigationStack {
          AddStackSheet()
        }
      }
    }
    .onChange(of: intentRouter.destination) { _, destination in
      guard let destination else { return }
      handle(destination)
      intentRouter.consume()
    }
  }

  @ViewBuilder
  private func tab<Content: View>(
    _ tab: AppTab,
    @ViewBuilder content: () -> Content
  ) -> some View {
    NavigationStack(path: pathBinding(for: tab)) {
      content()
        .navigationDestination(for: Route.self) { route in
          switch route {
          case .stack(let id):
            StackDetailView(stackID: id)
          }
        }
    }
    .tabItem { tab.label }
    .tag(tab)
  }

  private func pathBinding(for tab: AppTab) -> Binding<[Route]> {
    switch tab {
    case .today:
      Binding(get: { todayPath }, set: { todayPath = $0 })
    case .stacks:
      Binding(get: { stacksPath }, set: { stacksPath = $0 })
    case .lifestyle:
      Binding(get: { lifestylePath }, set: { lifestylePath = $0 })
    }
  }

  private func handle(_ destination: AppIntentRouter.Destination) {
    switch destination {
    case .today:
      selectedTab = .today
      todayPath = []
    case .stack(let id):
      selectedTab = .stacks
      stacksPath = [.stack(id)]
    }
  }
}
