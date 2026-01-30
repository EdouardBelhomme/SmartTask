# Story 3.2: Context Rules Data Model

Status: done

## Story

As a User,
I want to define what "Work" or "Home" means,
so that the app knows where these contexts apply.

## Acceptance Criteria

1. **Given** The app is running
   **When** I create a `ContextRule` model
   **Then** It stores a `name`, `coordinate`, and `radius`
2. **And** I can save these rules to SwiftData

## Tasks / Subtasks

- [x] Implement ContextRule Model (AC: 1)
  - [x] Created `Core/Models/ContextRule.swift` as a SwiftData `@Model`
  - [x] Properties: `id`, `name`, `latitude`, `longitude`, `radius`
- [x] Migrate Persistence (AC: 2)
  - [x] Updated `SmartTaskApp.swift` to include `ContextRule` in the schema
  - [x] Updated `LocationManager.swift` to use `ContextRule` instead of `UserDefaults` for storage
  - [x] Updated `LocationSettingsView.swift` to persist rules via `modelContext`

## Dev Notes

- **Architecture Compliance:** Place in `Core/Models/`.
- **Refactoring:** Moving from `UserDefaults` coordinates to a proper SwiftData model allows for more flexible context rules (e.g., adding multiple work locations).

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Migrated geofencing from hardcoded `UserDefaults` to a dynamic `ContextRule` SwiftData model.
- Refined `LocationManager` to reactively update monitoring when rules change.
- Verified `LocationSettingsView` correctly handles Create/Update operations for rules.

### Completion Notes List

- Context system is now extensible and persisted via SwiftData.
- Data model follows architecture and supports CloudKit (all properties have defaults).

### File List

- `SmartTask/Core/Models/ContextRule.swift`
- `SmartTask/App/SmartTaskApp.swift`
- `SmartTask/Core/Services/LocationManager.swift`
- `SmartTask/Features/Settings/LocationSettingsView.swift`
