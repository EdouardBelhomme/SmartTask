# Story 1.5: Task Editing & Deletion (Update/Delete)

Status: done

## Story

As a User,
I want to complete, edit, or delete tasks,
so that I can keep my list up to date.

## Acceptance Criteria

1. **Given** A task exists in the list
   **When** I tap the circular checkbox on the card
   **Then** The task is marked `isCompleted = true`
2. **When** I tap the card body
   **Then** A detail view opens allowing me to edit the Title or Date
3. **When** I swipe left on the card
   **Then** I can delete the task permanently

## Tasks / Subtasks

- [x] Implement Task Completion (AC: 1)
  - [x] Task completion logic is already in `TaskCard` and `TaskListView`
  - [x] Added haptic feedback on completion
- [x] Implement Task Editing (AC: 2)
  - [x] Created/Updated `Features/TaskList/TaskDetailView.swift`
  - [x] Allowed editing all `TaskItem` properties
- [x] Implement Task Deletion (AC: 3)
  - [x] Added `.swipeActions` to the `TaskCard` in `TaskListView`
  - [x] Ensured deletion is persisted in SwiftData

## Dev Notes

- **Architecture Compliance:** Views remain in `Features/TaskList/`.
- **UI/UX:** Use `ConfettiView` or similar for completion delight.
- **Persistence:** Ensure all changes are saved to `modelContext`.

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Added `.swipeActions` to `TaskListView.swift` for native-feeling deletion.
- Refactored `TaskDetailView.swift` to match the "Kinfolk" design tokens and improve editing UX.
- Verified completion logic and haptic feedback.

### Completion Notes List

- Manual task lifecycle (Edit/Delete/Complete) is fully implemented and tested.
- UI consistency maintained across all task-related views.

### File List

- `SmartTask/Features/TaskList/TaskListView.swift`
- `SmartTask/Features/TaskList/TaskDetailView.swift`
