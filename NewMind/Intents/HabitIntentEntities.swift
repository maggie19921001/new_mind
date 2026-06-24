import AppIntents
import Foundation

struct HabitStackEntity: AppEntity, Identifiable {
  static let typeDisplayRepresentation: TypeDisplayRepresentation = "習慣堆疊"
  static let defaultQuery = HabitStackQuery()

  let id: String
  let name: String
  let anchor: String
  let identityStatement: String

  var uuid: UUID? {
    UUID(uuidString: id)
  }

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(
      title: "\(name)",
      subtitle: "接在「\(anchor)」之後"
    )
  }

  init(stack: HabitStack) {
    id = stack.id.uuidString
    name = stack.name
    anchor = stack.anchor
    identityStatement = stack.identityStatement
  }
}

struct HabitStackQuery: EntityQuery, EntityStringQuery {
  func entities(for identifiers: [HabitStackEntity.ID]) async throws -> [HabitStackEntity] {
    await MainActor.run {
      HabitStore.shared.stacks(matching: identifiers).map(HabitStackEntity.init)
    }
  }

  func suggestedEntities() async throws -> [HabitStackEntity] {
    await MainActor.run {
      HabitStore.shared.stacks.map(HabitStackEntity.init)
    }
  }

  func entities(matching string: String) async throws -> [HabitStackEntity] {
    await MainActor.run {
      HabitStore.shared.stacks
        .filter { $0.name.localizedCaseInsensitiveContains(string) }
        .map(HabitStackEntity.init)
    }
  }

  func defaultResult() async -> HabitStackEntity? {
    await MainActor.run {
      HabitStore.shared.stacks.first.map(HabitStackEntity.init)
    }
  }
}

struct HabitStepEntity: AppEntity, Identifiable {
  static let typeDisplayRepresentation: TypeDisplayRepresentation = "習慣"
  static let defaultQuery = HabitStepQuery()

  let id: String
  let title: String
  let stackName: String
  let cue: String

  var uuid: UUID? {
    UUID(uuidString: id)
  }

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(
      title: "\(title)",
      subtitle: "\(stackName) · \(cue)"
    )
  }

  init(stack: HabitStack, step: HabitStep) {
    id = step.id.uuidString
    title = step.title
    stackName = stack.name
    cue = step.cue
  }
}

struct HabitStepQuery: EntityQuery, EntityStringQuery {
  func entities(for identifiers: [HabitStepEntity.ID]) async throws -> [HabitStepEntity] {
    await MainActor.run {
      HabitStore.shared.steps(matching: identifiers).map {
        HabitStepEntity(stack: $0.stack, step: $0.step)
      }
    }
  }

  func suggestedEntities() async throws -> [HabitStepEntity] {
    await MainActor.run {
      HabitStore.shared.suggestedSteps.map {
        HabitStepEntity(stack: $0.stack, step: $0.step)
      }
    }
  }

  func entities(matching string: String) async throws -> [HabitStepEntity] {
    await MainActor.run {
      HabitStore.shared.suggestedSteps
        .filter { item in
          item.step.title.localizedCaseInsensitiveContains(string)
            || item.stack.name.localizedCaseInsensitiveContains(string)
        }
        .map {
          HabitStepEntity(stack: $0.stack, step: $0.step)
        }
    }
  }

  func defaultResult() async -> HabitStepEntity? {
    await MainActor.run {
      HabitStore.shared.suggestedSteps.first.map {
        HabitStepEntity(stack: $0.stack, step: $0.step)
      }
    }
  }
}
