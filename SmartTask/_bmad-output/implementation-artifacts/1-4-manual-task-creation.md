# Story 1.4: Manual Task Creation (Create)

Status: done

## Story

As a User,
I want to quickly add a new task manually,
so that I can capture to-dos even without using smart features.

## Acceptance Criteria

1. **Given** I am on the Task List
   **When** I tap the "MagicFAB" (Floating Action Button) at the bottom right
   **Then** A sheet opens allowing me to enter a Title and optional Date
2. **And** Tapping "Save" persists the new `TaskItem` to SwiftData

## Tasks / Subtasks

- [x] Implement AddTaskView (AC: 1)
  - [x] Create/Update `Features/TaskList/AddTaskView.swift`
  - [x] Add fields: Title (Text), Details (Text Editor), DueDate (Toggle + DatePicker), Category (Picker)
- [x] Implement Persistence Logic (AC: 2)
  - [x] Create a `saveTask` function using `@Environment(\.modelContext)`
  - [x] Dismiss the sheet after successful save
- [x] UI Polish (AC: 1)
  - [x] Apply "Kinfolk" design to the form (rounded corners, soft colors)
  - [x] Add haptic feedback on successful save

## Dev Notes

- **Architecture Compliance:** Keep the view in `Features/TaskList/`.
- **UX Specs:** Use the "Kinfolk" theme colors and rounded typography.
- **Privacy:** All data is stored locally in SwiftData.

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Refined `AddTaskView.swift` with Kinfolk design tokens.
- Added explicit `details` field.
- Implemented haptic feedback on task creation.

### Completion Notes List

- `AddTaskView` now fully supports manual entry with title, details, category, and due date.
- Persistence via SwiftData is verified.
- UI styling is consistent with `DesignSystem.swift`.

### File List

- `SmartTask/Features/TaskList/AddTaskView.swift`
- `SmartTask/Core/Models/TaskItem.swift`
