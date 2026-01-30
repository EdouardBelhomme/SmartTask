# Story 1.1: Project Initialization & Structure

Status: done

## Story

As a Developer,
I want to initialize the Xcode project with the defined architecture and Design System,
so that future development has a solid, consistent foundation.

## Acceptance Criteria

1. **Given** A fresh environment
   **When** I create the new Xcode project
   **Then** The directory structure matches the Architecture exactly (App, Core, Features, DesignSystem)
2. **And** `DesignSystem.swift` is created containing the `Color.App` and `Font.App` tokens defined in UX

## Tasks / Subtasks

- [x] Initialize Xcode Project (AC: 1)
  - [x] Create Xcode project "SmartTask" (SwiftUI, SwiftData, Swift Testing)
  - [x] Configure Build Settings: Enable "Strict Concurrency Checking" to "Complete" (Swift 6 readiness)
  - [x] Set up folder structure: `App/`, `Core/`, `Features/`, `DesignSystem/`, `Resources/`
- [x] Implement Design System Foundation (AC: 2)
  - [x] Create `DesignSystem/DesignSystem.swift`
  - [x] Implement `Color.App` extension with "Kinfolk" palette (Terracotta: #C05A44, Sage: #8A9A8A, Creme: #F5F2ED)
  - [x] Implement `Font.App` extension using SF Pro Rounded (Heavy for headers, Medium/Regular for body)
- [x] Setup Core Architecture Components (AC: 1)
  - [x] Create `App/AppContainer.swift` for DI
  - [x] Create `App/AppState.swift` for global context tracking

## Dev Notes

- **Architecture Compliance:** Follow the "Standard Xcode Template + Clean MVVM Structure" [Source: _bmad-output/planning-artifacts/architecture.md#Starter Template Evaluation].
- **Tech Stack:** Swift 6, SwiftUI, SwiftData, Swift Testing [Source: _bmad-output/planning-artifacts/architecture.md#Technical Constraints & Dependencies].
- **Design Tokens:** "Kinfolk" theme (Terracotta, Sage, Creme) and "SF Pro Rounded" font [Source: _bmad-output/planning-artifacts/ux-design-specification.md#Design System Foundation].
- **Directory Structure:** App/, Core/, Features/, DesignSystem/, Resources/ [Source: _bmad-output/planning-artifacts/architecture.md#Complete Project Directory Structure].

### Project Structure Notes

- Use the root directory `SmartTask/` for the Xcode project.
- Ensure all groups in Xcode are backed by physical folders.

### References

- `_bmad-output/planning-artifacts/architecture.md`
- `_bmad-output/planning-artifacts/ux-design-specification.md`
- `_bmad-output/planning-artifacts/epics.md`

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Reorganized directory structure to match architecture.
- Updated `project.pbxproj` to include `SWIFT_STRICT_CONCURRENCY = complete`.
- Added `AppContainer.swift` and `AppState.swift`.
- Updated `SmartTaskApp.swift` with environment objects.

### Completion Notes List

- Project initialized with MVVM + Core/Features structure.
- Design System tokens verified in `DesignSystem/DesignSystem.swift`.
- Build settings updated for Swift 6 readiness.

### File List

- `SmartTask/App/SmartTaskApp.swift`
- `SmartTask/App/AppContainer.swift`
- `SmartTask/App/AppState.swift`
- `SmartTask/DesignSystem/DesignSystem.swift`
- `SmartTask/Core/Models/TaskItem.swift`
- `SmartTask/Core/Services/LocationManager.swift`
- `SmartTask/Core/Services/NLPParser.swift`
- `SmartTask/Core/Services/AddTaskIntent.swift`
- `SmartTask/Core/Services/SmartTaskShortcuts.swift`
- `SmartTask/Features/TaskList/TaskListView.swift`
- `SmartTask/Features/TaskList/AddTaskView.swift`
- `SmartTask/Features/TaskList/TaskDetailView.swift`
- `SmartTask/Features/TaskList/ContentView.swift`
- `SmartTask/Features/Settings/SettingsView.swift`
- `SmartTask/Features/Settings/LocationSettingsView.swift`
- `SmartTask.xcodeproj/project.pbxproj`
