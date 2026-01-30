# Story 1.3: Task List View (Read)

Status: done

## Story

As a User,
I want to see my tasks in a clean, card-based list,
so that I can quickly review what I need to do.

## Acceptance Criteria

1. **Given** The app has launched
   **When** I view the main screen
   **Then** I see a `TaskListView` (Features/TaskList) fetching tasks via `@Query`
2. **And** Tasks are displayed using a reusable `TaskCard` component with rounded corners (20px) and soft shadows

## Tasks / Subtasks

- [x] Implement TaskCard Component (AC: 2)
  - [x] Create `Features/TaskList/Components/TaskCard.swift`
  - [x] Apply "Kinfolk" design: 24pt corner radius, soft shadows, and card styling from `DesignSystem`
- [x] Implement TaskListView (AC: 1)
  - [x] Update `Features/TaskList/TaskListView.swift` to use `@Query` for fetching `TaskItem`
  - [x] Iterate through tasks and display them using `TaskCard`
  - [x] Implement empty state when no tasks are present
- [x] Update Navigation (AC: 1)
  - [x] Ensure `ContentView` correctly displays the `TaskListView`

## Dev Notes

- **Architecture Compliance:** Keep views in `Features/TaskList/`.
- **UI/UX:** Use the `cardStyle()` and `titleStyle()` modifiers from `DesignSystem.swift`.
- **Data:** Sort tasks by `dueDate` or `createdAt` by default.

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Created `TaskCard.swift` with Kinfolk design tokens.
- Refactored `TaskListView.swift` to use `TaskCard`.
- Integrated `AppState` for contextual filtering in `TaskListView`.
- Updated `FilterChip.swift` for design consistency.

### Completion Notes List

- `TaskCard` component implemented with 24pt corner radius and soft context-aware shadows.
- `TaskListView` successfully displays tasks via `@Query` with filtering logic tied to `AppState`.
- Empty state and UI polish applied to match UX specs.

### File List

- `SmartTask/Features/TaskList/Components/TaskCard.swift`
- `SmartTask/Features/TaskList/Components/FilterChip.swift`
- `SmartTask/Features/TaskList/TaskListView.swift`
- `SmartTask/Features/TaskList/ContentView.swift`
- `SmartTask/App/AppState.swift`
