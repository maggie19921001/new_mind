import Foundation
import Observation

enum HabitStoreError: LocalizedError {
  case stackNotFound
  case stepNotFound

  var errorDescription: String? {
    switch self {
    case .stackNotFound:
      "找不到這個習慣堆疊。"
    case .stepNotFound:
      "找不到這個習慣。"
    }
  }
}

@MainActor
@Observable
final class HabitStore {
  static let shared = HabitStore()

  private let defaults: UserDefaults
  private let defaultsKey = "newMind.habitStacks.v1"

  var stacks: [HabitStack]

  private init(defaults: UserDefaults = .standard) {
    self.defaults = defaults

    if let data = defaults.data(forKey: defaultsKey),
       let decoded = try? JSONDecoder().decode([HabitStack].self, from: data) {
      stacks = decoded
    } else {
      stacks = HabitStack.sampleStacks
    }
  }

  var totalStepsToday: Int {
    stacks.reduce(0) { $0 + $1.steps.count }
  }

  var completedStepsToday: Int {
    stacks.reduce(0) { $0 + $1.completedCountToday }
  }

  var todayProgress: Double {
    guard totalStepsToday > 0 else { return 0 }
    return Double(completedStepsToday) / Double(totalStepsToday)
  }

  func stack(with id: UUID) -> HabitStack? {
    stacks.first(where: { $0.id == id })
  }

  func stacks(matching identifiers: [String]) -> [HabitStack] {
    stacks.filter { identifiers.contains($0.id.uuidString) }
  }

  func steps(matching identifiers: [String]) -> [(stack: HabitStack, step: HabitStep)] {
    flattenedSteps.filter { identifiers.contains($0.step.id.uuidString) }
  }

  var suggestedSteps: [(stack: HabitStack, step: HabitStep)] {
    let incomplete = flattenedSteps.filter { !$0.step.isCompletedToday }
    return incomplete.isEmpty ? flattenedSteps : incomplete
  }

  func nextStep(in stackID: UUID? = nil) -> (stack: HabitStack, step: HabitStep)? {
    let sourceStacks: [HabitStack]
    if let stackID, let stack = stack(with: stackID) {
      sourceStacks = [stack]
    } else {
      sourceStacks = stacks
    }

    for stack in sourceStacks {
      if let step = stack.steps.first(where: { !$0.isCompletedToday }) {
        return (stack, step)
      }
    }

    return sourceStacks.compactMap { stack in
      stack.steps.first.map { (stack, $0) }
    }.first
  }

  @discardableResult
  func checkIn(stepID: UUID, note: String? = nil) throws -> HabitStep {
    guard let stackIndex = stacks.firstIndex(where: { stack in
      stack.steps.contains(where: { $0.id == stepID })
    }) else {
      throw HabitStoreError.stepNotFound
    }

    guard let stepIndex = stacks[stackIndex].steps.firstIndex(where: { $0.id == stepID }) else {
      throw HabitStoreError.stepNotFound
    }

    let dayKey = DayKey.today
    stacks[stackIndex].steps[stepIndex].completedDayKeys.insert(dayKey)

    if let note, !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      stacks[stackIndex].steps[stepIndex].notesByDayKey[dayKey] = note
    }

    persist()
    return stacks[stackIndex].steps[stepIndex]
  }

  @discardableResult
  func checkIn(stepIDString: String, note: String? = nil) throws -> HabitStep {
    guard let id = UUID(uuidString: stepIDString) else {
      throw HabitStoreError.stepNotFound
    }

    return try checkIn(stepID: id, note: note)
  }

  func addStack(
    name: String,
    anchor: String,
    identityStatement: String,
    firstStepTitle: String,
    estimatedMinutes: Int
  ) {
    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedAnchor = anchor.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedIdentity = identityStatement.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedStep = firstStepTitle.trimmingCharacters(in: .whitespacesAndNewlines)

    let newStack = HabitStack(
      name: trimmedName.isEmpty ? "新的生活堆疊" : trimmedName,
      anchor: trimmedAnchor.isEmpty ? "一個已經存在的動作後" : trimmedAnchor,
      identityStatement: trimmedIdentity.isEmpty ? "我是會慢慢變成理想樣子的人。" : trimmedIdentity,
      colorName: "mint",
      steps: [
        HabitStep(
          title: trimmedStep.isEmpty ? "一個小到不會抗拒的行動" : trimmedStep,
          cue: trimmedAnchor.isEmpty ? "完成原本的動作後" : trimmedAnchor,
          estimatedMinutes: max(1, estimatedMinutes),
          repeatHint: "每天"
        ),
      ]
    )

    stacks.insert(newStack, at: 0)
    persist()
  }

  private var flattenedSteps: [(stack: HabitStack, step: HabitStep)] {
    stacks.flatMap { stack in
      stack.steps.map { step in
        (stack, step)
      }
    }
  }

  private func persist() {
    guard let data = try? JSONEncoder().encode(stacks) else { return }
    defaults.set(data, forKey: defaultsKey)
  }
}
