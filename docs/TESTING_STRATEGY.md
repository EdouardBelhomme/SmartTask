# Testing Strategy 🧪

SmartTask employs a **Hybrid Testing Strategy** to ensure high reliability and fast feedback loops.

| Layer            | Framework       | Coverage                                | Speed |
| :--------------- | :-------------- | :-------------------------------------- | :---- |
| **Logic (Unit)** | `Swift Testing` | Services (Task, Notification, Location) | Fast  |
| **Flow (UI)**    | `XCTest`        | Onboarding, Task Creation               | Slow  |

## Unit Tests (Fast)

Located in `SmartTaskTests/`.
Run with `Cmd+U`.

**Scope:**

- **Business Logic:** Recurrence calculation, Task completion state.
- **Parsing:** NLP date extraction, Category detection.
- **Persistence:** Saving/Loading form SwiftData (InMemory container).

## UI Tests (E2E)

Located in `SmartTaskUITests/`.
Requires the **Simulator** or a Device to run.

**Scope:**

- **Critical Paths:** User installs app -> Completes Onboarding -> Adds Task.
- **Visuals:** Verifies elements appear on screen.

### The "Runner" App

When running UI Tests, Xcode installs a helper app called `SmartTaskUITests-Runner`.

> **Note:** This is normal behavior. The Runner app "drives" the main app by simulating touch events. It is **not** included in the final App Store release.

## Code Coverage

We target **80% Code Coverage** on critical services.
To view coverage:

1.  Run Tests (`Cmd+U`).
2.  Open the **Report Navigator** (Last tab in Xcode navigator).
3.  Select "Coverage" in the test report.
