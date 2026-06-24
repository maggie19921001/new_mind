import AppIntents

struct NewMindShortcuts: AppShortcutsProvider {
  static var shortcutTileColor: ShortcutTileColor = .teal

  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: CheckInHabitIntent(),
      phrases: [
        "在 \(.applicationName) 打卡",
        "用 \(.applicationName) 完成習慣",
      ],
      shortTitle: "習慣打卡",
      systemImageName: "checkmark.circle"
    )

    AppShortcut(
      intent: StartNextHabitIntent(),
      phrases: [
        "用 \(.applicationName) 開始下一個習慣",
        "問 \(.applicationName) 下一步",
      ],
      shortTitle: "下一步",
      systemImageName: "forward.circle"
    )

    AppShortcut(
      intent: OpenTodayPlanIntent(),
      phrases: [
        "打開 \(.applicationName) 今日計畫",
        "查看 \(.applicationName) 的今天",
      ],
      shortTitle: "今日計畫",
      systemImageName: "calendar"
    )

    AppShortcut(
      intent: OpenHabitStackIntent(),
      phrases: [
        "用 \(.applicationName) 開啟習慣堆疊",
        "查看 \(.applicationName) 的堆疊",
      ],
      shortTitle: "開啟堆疊",
      systemImageName: "square.stack.3d.up"
    )
  }
}
