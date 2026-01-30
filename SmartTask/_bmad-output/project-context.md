---
project_name: 'SmartTask'
user_name: 'Edouard'
date: '2026-01-27'
sections_completed: ['technology_stack', 'critical_rules', 'language_rules', 'framework_rules', 'testing_rules', 'quality_workflow_rules', 'dont_miss_rules']
status: 'complete'
rule_count: 43
optimized_for_llm: true
---

# Project Context for AI Agents

_This file contains critical rules and patterns that AI agents must follow when implementing code in this project. Focus on unobvious details that agents might otherwise miss._

---

## Technology Stack & Versions
- **Language:** Swift 6+ (Strict Concurrency Enabled)
- **UI Framework:** SwiftUI (iOS 17+)
- **Persistence:** SwiftData (Host in CloudKit enabled)
- **Testing:** Swift Testing (XCTest as fallback)
- **System Frameworks:**
  - `NaturalLanguage` (NLP parsing)
  - `CoreLocation` (Geofencing)
  - `AppIntents` (Siri & Shortcuts)
  - `FocusFilterIntent` (Focus Modes)
- **CI/CD:** Github Actions

## Critical Implementation Rules

### Language-Specific Rules (Swift)
- **Concurrency:** Always use Structured Concurrency (`async`/`await`). Avoid completion closures where possible.
- **Error Handling:** Use `do-catch` with explicit `enum Error` types.
- **Strong Typing:** Avoid `Any` or `AnyObject`. Prefer Protocols and Generics.
- **Access Control:** Use `private` and `final` by default to encapsulate logic and optimize compilation.
- **Safety:** Use `if let` or `guard let` for safe unwrapping. Avoid force unwrap (`!`) except in tests or previews.

### Framework-Specific Rules
**SwiftUI:**
- **Data Flow:** Prefer `@Observable` macros for ViewModels (iOS 17+ style).
- **Composition:** Break down complex views into smaller, reusable components.
- **Previews:** Ensure every view has a functional `#Preview` with mocked data.
- **Modifiers:** Use custom `ViewModifier` for reusable styles instead of code duplication.

**SwiftData:**
- **Models:** Mark model classes with `@Model` and `final`.
- **Context:** Access data context via `@Environment(\.modelContext)` in views.
- **Querying:** Use `@Query` for fetching data directly in views with automatic observation.
- **CloudKit Compatibility:** Use only CloudKit-compatible types (String, Int, Date, Data) in `@Model`. Avoid complex enums without `RawValue`.

### Testing Rules
- **Framework:** Use **Swift Testing** (`@Test`, `#expect`) as the primary standard.
- **Scope:** Unit test all core business logic (NLP, Parsing, Geofencing) using mocks.
- **Isolation:** Never test against the live SwiftData container or CoreLocation. Use `ModelContainer(for: ..., inMemory: true)` and protocol-based mocks.
- **UI Tests:** Reserve XCTest for critical user journey UI tests.
- **Naming:** Follow `test_feature_condition_expectation` pattern.

### Code Quality & Style Rules
- **Formatting:** Follow standard Xcode indentation (4 spaces).
- **Naming:** CamelCase for variables/functions, PascalCase for types.
- **Documentation:** Document complex public APIs using standard Swift Doc comments.
- **Structure:** Organize code by Feature (e.g., /Features/TaskList/) rather than by Type (e.g., /Views/).

### Development Workflow Rules
- **Commits:** Use clear, atomic messages (e.g., "feat(nlp): add date parsing logic").
- **Branches:** Use feature branches (e.g., `feature/nlp-parsing`).
- **CI/CD:** Ensure all code passes build and tests via Github Actions before merging.

### Critical Don't-Miss Rules
- **Privacy First:** processing (NLP, Location) must happen **on-device**. No third-party servers.
- **Main Thread Safety:** Perform heavy operations (Parsing, DB writes) off the main thread using `Task` or Actors.
- **Permissions:** Always check authorization status (Location, Notification) before API calls. Handle "Denied" states gracefully.
- **Memory Management:** Watch for retain cycles in closures and delegates. Use `[weak self]`.

---

## Usage Guidelines

**For AI Agents:**
- Read this file before implementing any code
- Follow ALL rules exactly as documented
- When in doubt, prefer the more restrictive option
- Update this file if new patterns emerge

**For Humans:**
- Keep this file lean and focused on agent needs
- Update when technology stack changes
- Review quarterly for outdated rules
- Remove rules that become obvious over time

Last Updated: 2026-01-27