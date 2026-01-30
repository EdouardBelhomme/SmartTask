# Story 2.1: NLP Parser Service

Status: done

## Story

As a Developer,
I want a service that extracts dates and intent from string input,
so that I can turn "Meeting Friday" into a structured Task object.

## Acceptance Criteria

1. **Given** The string "Buy milk tomorrow at 5pm"
   **When** Passed to `NLPParser.parse()`
   **Then** It returns a result containing the title "Buy milk" and a Date object set to tomorrow 17:00
2. **And** It uses `NSDataDetector` for the date extraction to ensure privacy (on-device)

## Tasks / Subtasks

- [x] Implement NLPParser (AC: 1, 2)
  - [x] Create `Core/Services/NLPParser.swift`
  - [x] Implement `parse(text: String) -> ParsedTask`
  - [x] Integrate `NSDataDetector` for date detection
- [x] Implement Title Extraction (AC: 1)
  - [x] Add logic to remove the date token from the original string to extract the task title
- [x] Unit Tests for NLPParser (AC: 1)
  - [x] Create `NLPParserTests.swift`
  - [x] Test cases: "tomorrow", "Friday at 2pm", "Next Monday", "Buy milk today"

## Dev Notes

- **Architecture Compliance:** Place in `Core/Services/`.
- **Privacy:** `NSDataDetector` is a local system framework, satisfying NFR1.
- **Complexity:** Start with simple date/title extraction.

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Verified `NLPParser.swift` logic for date and category extraction.
- Created comprehensive `NLPParserTests.swift`.
- Implementation handles multi-task intent via `parseComplexIntent`.

### Completion Notes List

- `NLPParser` is fully functional and supports on-device processing.
- Successfully extracts titles, dates, and categories from natural language.

### File List

- `SmartTask/Core/Services/NLPParser.swift`
- `SmartTaskTests/NLPParserTests.swift`
