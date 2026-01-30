# Story 1.2: Task Data Model & CloudKit Sync

Status: done

## Story

As a User,
I want my tasks to be saved locally and synced to iCloud,
so that my data is safe and available across my devices.

## Acceptance Criteria

1. **Given** The project is initialized
   **When** I create the `TaskItem` SwiftData model in `Core/Models/`
   **Then** It must include properties: `id` (UUID), `title` (String), `isCompleted` (Bool), `dueDate` (Date?), `priority` (Int)
2. **And** The SwiftData container is initialized with CloudKit mirroring enabled

## Tasks / Subtasks

- [ ] Implement TaskItem Model (AC: 1)
  - [ ] Create `Core/Models/TaskItem.swift` as a SwiftData `@Model`
  - [ ] Add properties: `id`, `title`, `isCompleted`, `dueDate`, `priority`
  - [ ] Add initializer
- [ ] Configure SwiftData with CloudKit (AC: 2)
  - [ ] Update `SmartTaskApp.swift` to ensure ModelConfiguration supports CloudKit
  - [ ] Verify entitlements include iCloud/CloudKit if possible (manual check)
- [ ] Unit Tests for Model (AC: 1)
  - [ ] Create `TaskItemTests.swift`
  - [ ] Verify initialization and default values

## Dev Notes

- **Architecture Compliance:** Place models in `Core/Models/`.
- **Persistence:** Use SwiftData with `isStoredInMemoryOnly: false` (except in tests).
- **CloudKit:** SwiftData requires all properties to be optional or have default values for CloudKit mirroring.

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

### Completion Notes List

### File List
