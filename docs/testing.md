# Testing

## Overview

SmartTask uses **Swift Testing** for unit tests and **XCTest** for UI tests. Tests are automatically run via **GitHub Actions** on every push.

---

## Test Structure

```mermaid
flowchart LR
    subgraph Unit["Unit Tests (Swift Testing)"]
        A["TaskItemTests"]
        B["TaskServiceTests"]
        C["NLPParserTests"]
        D["NotificationServiceTests"]
        E["LocationManagerTests"]
        F["DateExtensionTests"]
        G["SmartTaskTests"]
    end

    subgraph UI["UI Tests (XCTest)"]
        H["OnboardingUITests"]
        I["TaskCreationUITests"]
        J["CalendarNavigationUITests"]
        K["SmartTaskUITests"]
        L["SmartTaskUITestsLaunchTests"]
    end

    style Unit fill:#81B29A,color:#fff
    style UI fill:#E07A5F,color:#fff
```

---

## Unit Tests

### `TaskItemTests`

Validates the `TaskItem` model: initialization, default values, parent-child relationships.

### `TaskServiceTests`

Tests `TaskService`: toggle completion, parent ↔ child propagation, recurrence, task spawning. Uses `MockWidgetReloader` to avoid `WidgetCenter` deadlocks.

### `NLPParserTests`

Tests the NLP engine: date detection, categories (keywords + embeddings), recurrence, subtasks, multi-tasks.

### `NotificationServiceTests`

Tests `NotificationService`: scheduling, cancellation, permissions.

### `LocationManagerTests`

Tests `LocationManager`: save/delete locations, loading.

### `DateExtensionTests`

Tests `Date+Calendar` extensions: `startOfWeek`, `daysInWeek`, `daysInMonth`, `isSameDay`, `isToday`.

---

## UI Tests

### `OnboardingUITests`

Full onboarding walkthrough: Welcome → Notifications → Location → Widget → App.

### `TaskCreationUITests`

Task creation via Smart Input: text entry, NLP parsing verification.

### `CalendarNavigationUITests`

Navigation between the 4 calendar views: segment picker, ← → navigation.

---

## Launch Arguments

| Argument             | Effect            | Used By                                            |
| -------------------- | ----------------- | -------------------------------------------------- |
| `--reset-onboarding` | Resets onboarding | `OnboardingUITests`                                |
| `--skip-onboarding`  | Skips onboarding  | `TaskCreationUITests`, `CalendarNavigationUITests` |

---

## CI/CD — GitHub Actions

**File:** `.github/workflows/ios.yml`

```mermaid
flowchart LR
    A["Push / PR"] --> B["GitHub Actions"]
    B --> C["xcodebuild build"]
    C --> D["xcodebuild test"]
    D --> E{Tests OK?}
    E -->|Yes| F["✅ Build Success"]
    E -->|No| G["❌ Build Failed"]
```

### Configuration

| Parameter     | Value          |
| ------------- | -------------- |
| **Runner**    | macOS (latest) |
| **Xcode**     | 26.2+          |
| **Simulator** | iPhone 17 Pro  |
| **Scheme**    | SmartTask      |

### CI Protection — `WidgetReloading`

`TaskService` uses dependency injection (`WidgetReloading` protocol) to replace `WidgetCenter.shared.reloadAllTimelines()` with a `MockWidgetReloader` during tests. Without this, calling `WidgetCenter` in the CI environment causes a **deadlock** and timeout.

---

## Commands

```bash
# Build
xcodebuild -project SmartTask.xcodeproj \
           -scheme SmartTask \
           -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
           -quiet build

# Unit + UI tests
xcodebuild test -project SmartTask.xcodeproj \
                -scheme SmartTask \
                -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```
