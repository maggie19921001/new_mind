# NewMind

NewMind is a small SwiftUI habit builder centered on habit stacking: users attach tiny habits to an existing anchor, check them off quickly, and grow a lifestyle one small step at a time.

## First App Intents pass

- `CheckInHabitIntent`: completes a habit from Shortcuts or Siri without opening the app.
- `StartNextHabitIntent`: returns the next incomplete step in a selected stack.
- `OpenTodayPlanIntent`: opens the app to today's plan.
- `OpenHabitStackIntent`: opens a selected habit stack inside the app.

The first system-facing entity surface is deliberately small: `HabitStackEntity` and `HabitStepEntity` expose only identifiers and display text needed for system pickers and routing.

## Project

Open `NewMind.xcodeproj` in Xcode 16 or newer. The app targets iOS 17+ and uses SwiftUI, Observation, and App Intents.
# new_mind
