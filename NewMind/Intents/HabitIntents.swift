import AppIntents
import Foundation

struct CheckInHabitIntent: AppIntent {
  static let title: LocalizedStringResource = "打卡習慣"
  static let description = IntentDescription("不用開啟 NewMind，就能完成一個今天的習慣打卡。")
  static let openAppWhenRun = false

  @Parameter(title: "習慣")
  var habit: HabitStepEntity

  @Parameter(title: "備註")
  var note: String?

  func perform() async throws -> some IntentResult & ProvidesDialog {
    let completedStep = try await MainActor.run {
      try HabitStore.shared.checkIn(stepIDString: habit.id, note: note)
    }

    return .result(
      dialog: "已完成「\(completedStep.title)」。目前連續 \(completedStep.streak()) 天。"
    )
  }
}

struct StartNextHabitIntent: AppIntent {
  static let title: LocalizedStringResource = "開始下一個習慣"
  static let description = IntentDescription("取得今天下一個可做的習慣綁定步驟。")
  static let openAppWhenRun = false

  @Parameter(title: "堆疊")
  var stack: HabitStackEntity?

  func perform() async throws -> some IntentResult & ProvidesDialog {
    let next = await MainActor.run {
      HabitStore.shared.nextStep(in: stack?.uuid)
    }

    guard let next else {
      return .result(dialog: "目前沒有可開始的習慣。")
    }

    return .result(
      dialog: "下一步是「\(next.step.title)」，接在「\(next.step.cue)」之後，大約 \(next.step.estimatedMinutes) 分鐘。"
    )
  }
}

struct OpenTodayPlanIntent: AppIntent {
  static let title: LocalizedStringResource = "開啟今日計畫"
  static let description = IntentDescription("開啟 NewMind 並查看今天的習慣堆疊。")
  static let openAppWhenRun = true

  func perform() async throws -> some IntentResult {
    await MainActor.run {
      AppIntentRouter.shared.openToday()
    }

    return .result()
  }
}

struct OpenHabitStackIntent: AppIntent {
  static let title: LocalizedStringResource = "開啟習慣堆疊"
  static let description = IntentDescription("開啟 NewMind 並前往指定的習慣堆疊。")
  static let openAppWhenRun = true

  @Parameter(title: "堆疊")
  var stack: HabitStackEntity

  func perform() async throws -> some IntentResult {
    guard let id = stack.uuid else {
      return .result()
    }

    await MainActor.run {
      AppIntentRouter.shared.openStack(id: id)
    }

    return .result()
  }
}
