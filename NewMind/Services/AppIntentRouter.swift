import Foundation
import Observation

@MainActor
@Observable
final class AppIntentRouter {
  enum Destination: Equatable {
    case today
    case stack(UUID)
  }

  static let shared = AppIntentRouter()

  var destination: Destination?

  private init() {}

  func openToday() {
    destination = .today
  }

  func openStack(id: UUID) {
    destination = .stack(id)
  }

  func consume() {
    destination = nil
  }
}
