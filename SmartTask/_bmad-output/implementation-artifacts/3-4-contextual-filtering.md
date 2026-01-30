Status: done

## Story

As a User,
I want to see only tasks relevant to my current location,
so that I am not distracted by unrelated to-dos.

## Acceptance Criteria

1. **Given** My current context is "Work"
   **When** I view the Task List
   **Then** It automatically filters to show only tasks tagged "Work"
2. **And** The UI theme (header color) changes to reflect the active context

## Tasks / Subtasks

- [x] Implement Automatic Filtering (AC: 1)
  - [x] Updated `FilteredTaskList` in `TaskListView.swift` to reactively filter based on `AppState.currentContext`
- [x] Implement Dynamic Theming (AC: 2)
  - [x] Updated `TaskListView.swift` header to change background color/accent based on the active context
  - [x] Used `Color.Brand.work`, `Color.Brand.personal`, etc. for semantic coloring

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Unified `TaskListView` filtering around `AppState.currentContext`.
- Added dynamic background and accent coloring to the main dashboard.
- Verified that `@Query` updates correctly when the filter changes.

### Completion Notes List

- Context-aware filtering is fully implemented.
- UI provides clear visual cues (colors, banners) indicating the active context.

### File List

- `SmartTask/Features/TaskList/TaskListView.swift`
