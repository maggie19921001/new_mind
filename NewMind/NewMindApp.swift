import SwiftUI

@main
@MainActor
struct NewMindApp: App {
  @State private var habitStore = HabitStore.shared
  @State private var intentRouter = AppIntentRouter.shared

  var body: some Scene {
    WindowGroup {
      AppView()
        .environment(habitStore)
        .environment(intentRouter)
    }
  }
}
