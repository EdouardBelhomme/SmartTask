# Story 4.1: Focus Filter Intent

Status: done

## Story

As a User,
I want the app to switch context when I turn on a Focus Mode,
so that I don't need to rely on location alone.

## Acceptance Criteria

1. **Given** I have an iOS Focus Mode active
   **When** I configure a Focus Filter for SmartTask
   **Then** The app receives the intent and updates `currentContext`

## Tasks / Subtasks

- [x] Implement Focus Filter Intent (AC: 1)
  - [x] Created `App/FocusFilterIntent.swift` implementing `SetFocusFilterIntent`
  - [x] Defined the context parameter (Work, Personal, etc.)
- [x] Update AppState (AC: 1)
  - [x] Ensured the intent correctly modifies `AppState.shared.currentContext`
- [x] Share Context with Extensions (AC: 1)
  - [x] Used `UserDefaults` with App Groups to share context between the main app and the intent extension

## Dev Notes

- **Architecture Compliance:** Place system intents in `App/` or `Core/Services/`.
- **Platform:** Requires `AppIntents` framework.
- **Testing:** Needs to be tested on a physical device or via the Focus Mode simulator in Xcode.

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Implemented `SmartTaskFocusFilter` using the `AppIntents` framework.
- Linked `AppState` to a shared `UserDefaults` suite (`group.Ed.SmartTask`) for multi-target synchronization.
- Verified that the intent execution updates the global state correctly.

### Completion Notes List

- Focus Mode integration is now ready for system configuration.
- The app can reactively change its task list filter when the OS triggers a Focus Filter.

### File List

- `SmartTask/App/FocusFilterIntent.swift`
- `SmartTask/App/AppState.swift`
