# Story 2.2: Smart Input UI Integration

Status: done

## Story

As a User,
I want to type my task naturally in the creation sheet,
so that I don't have to fiddle with date pickers.

## Acceptance Criteria

1. **Given** I am in the Add Task sheet
   **When** I type "Lunch with Mom next Sunday" into the title field
   **Then** The UI visually highlights "next Sunday" as a detected date token
2. **And** A preview shows the calculated date

## Tasks / Subtasks

- [x] Implement NLP Real-time Preview (AC: 2)
  - [x] Update `AddTaskView.swift` to use `NLPParser` as the user types
  - [x] Add a `ParsedPreview` view that shows the detected date and category
- [x] Implement Token Highlighting (AC: 1)
  - [x] Add logic to visually represent the extracted data (e.g., a "pill" or "token" showing the detected date)
- [x] Update Task Creation (AC: 2)
  - [x] Ensure the final task created uses the NLP-extracted data by default

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Integrated `NLPParser` into `AddTaskView.swift`.
- Added real-time preview tokens for date and category.
- Refined `addTask` logic to blend NLP results with manual overrides.

### Completion Notes List

- User now receives immediate visual confirmation of NLP parsing.
- Tasks are created with structured data extracted from the title.

### File List

- `SmartTask/Features/TaskList/AddTaskView.swift`
