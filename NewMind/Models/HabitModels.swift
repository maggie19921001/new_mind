import Foundation

struct HabitStack: Identifiable, Codable, Hashable {
  var id: UUID = UUID()
  var name: String
  var anchor: String
  var identityStatement: String
  var colorName: String
  var steps: [HabitStep]
  var createdAt: Date = Date()

  var completedCountToday: Int {
    steps.filter(\.isCompletedToday).count
  }

  var progressToday: Double {
    guard !steps.isEmpty else { return 0 }
    return Double(completedCountToday) / Double(steps.count)
  }

  var nextStep: HabitStep? {
    steps.first(where: { !$0.isCompletedToday }) ?? steps.first
  }
}

struct HabitStep: Identifiable, Codable, Hashable {
  var id: UUID = UUID()
  var title: String
  var cue: String
  var estimatedMinutes: Int
  var repeatHint: String
  var completedDayKeys: Set<String> = []
  var notesByDayKey: [String: String] = [:]

  var isCompletedToday: Bool {
    completedDayKeys.contains(DayKey.today)
  }

  func streak(calendar: Calendar = .current, starting date: Date = Date()) -> Int {
    var currentDate = date
    var count = 0

    while completedDayKeys.contains(DayKey.key(for: currentDate, calendar: calendar)) {
      count += 1
      guard let previousDay = calendar.date(byAdding: .day, value: -1, to: currentDate) else {
        break
      }
      currentDate = previousDay
    }

    return count
  }
}

enum DayKey {
  static var today: String {
    key(for: Date())
  }

  static func key(for date: Date, calendar: Calendar = .current) -> String {
    let components = calendar.dateComponents([.year, .month, .day], from: date)
    let year = components.year ?? 0
    let month = components.month ?? 0
    let day = components.day ?? 0
    return String(format: "%04d-%02d-%02d", year, month, day)
  }
}

extension HabitStack {
  static let sampleStacks: [HabitStack] = [
    HabitStack(
      name: "清晨啟動",
      anchor: "倒第一杯水後",
      identityStatement: "我是會先照顧身體與注意力的人。",
      colorName: "teal",
      steps: [
        HabitStep(
          title: "喝水 300ml",
          cue: "杯子碰到桌面",
          estimatedMinutes: 1,
          repeatHint: "每天早上"
        ),
        HabitStep(
          title: "伸展肩頸",
          cue: "喝完水後",
          estimatedMinutes: 3,
          repeatHint: "工作日前"
        ),
        HabitStep(
          title: "寫下一件今天最重要的事",
          cue: "打開筆記本後",
          estimatedMinutes: 2,
          repeatHint: "每天"
        ),
      ]
    ),
    HabitStack(
      name: "睡前降速",
      anchor: "手機接上充電線後",
      identityStatement: "我是會替明天保留能量的人。",
      colorName: "indigo",
      steps: [
        HabitStep(
          title: "整理床邊 2 分鐘",
          cue: "手機開始充電",
          estimatedMinutes: 2,
          repeatHint: "睡前"
        ),
        HabitStep(
          title: "記錄一個完成",
          cue: "床邊變整齊後",
          estimatedMinutes: 2,
          repeatHint: "睡前"
        ),
      ]
    ),
  ]
}
