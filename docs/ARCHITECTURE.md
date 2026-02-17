# Architecture & Technical Design

SmartTask is built on modern iOS paradigms, prioritizing **Local Privacy**, **Reactive UI**, and **Clean Architecture**.

## 🏗️ High-Level Structre

The application follows a **MVVM (Model-View-ViewModel)** pattern, enhanced with **Service-Oriented Architecture** for core logic.

```mermaid
graph TD
    UI[SwiftUI Views] <--> VM[ViewModels / @Observables]
    VM <--> Services[Service Layer]
    Services <--> CD[SwiftData / CoreLocation / NLP]

    subgraph Services
        TS[TaskService]
        NS[NotificationService]
        LM[LocationManager]
    end
```

### Key Components

1.  **Views (Features/):** Pure SwiftUI components. Responsible _only_ for rendering the state.
2.  **App State (App/AppState.swift):** Global source of truth (`@Observable`) for navigation and theme.
3.  **Services (Core/Services/):**
    - `TaskService`: Handles CRUD, Recurrence logic, and SwiftData interactions.
    - `NotificationService`: Manages `UNUserNotificationCenter` scheduling and cancellation.
    - `LocationManager`: Wraps `CLLocationManager` to handle geofencing and user position.
4.  **Models (Core/Models/):**
    - `TaskItem`: The central entity (Title, Date, Category, Priority).
    - `UserProfile`: Stores user preferences (Name, Onboarding status).

## 💾 Data Persistence (SwiftData)

SmartTask uses **SwiftData** for local persistence.

- **Privacy First:** All data is stored in a structured SQLite database on the device. No external API calls are made to save tasks.
- **App Groups:** The database is stored in a shared container (`group.com.belhomme.SmartTask`) to allow access from both the **Main App** and **Widgets**.

## 🧠 Natural Language Processing (NLP)

The "Smart Input" feature uses the `NSLinguisticTagger` and `Regex` API.

1.  **Input:** User types "Buy milk tomorrow at 5pm".
2.  **Parser:**
    - Extracts Date: "tomorrow at 5pm" -> `Date()` object.
    - Extracts Intent: "Buy" -> Category: Shopping.
3.  **Output:** A structured `TaskItem` ready to be saved.

## 📍 Geofencing System

SmartTask monitors user entry/exit in defined circular regions.

- **Technology:** `CLMonitor` (iOS 26+) for low-power background monitoring.
- **Logic:**
  - When entering "Work" zone -> Send "Work Focus" notification.
  - When entering "Supermarket" zone -> Filter list to show "Shopping" tasks.

## ⚙️ Core Algorithms

### 1. Smart Input (NLP)

The `NLPParser` uses a hybrid approach combining Regex and Apple's Natural Language framework.

```mermaid
graph LR
    Input["User Input"] --> Tokenizer
    Tokenizer --> Vectors["Vector Search (NLEmbedding)"]
    Tokenizer --> Regex["Regex / NSDataDetector"]

    Vectors --> Category["Category (e.g. Health)"]
    Regex --> Date["Date (e.g. Tomorrow)"]
    Regex --> Recur["Recurrence (e.g. Weekly)"]

    Category --> Result["ParsedTask"]
    Date --> Result
    Recur --> Result
```

- **Vector Search:** Uses `NLEmbedding` to calculate semantic distance between user input and category anchors (e.g., "Gym" is close to "Health").
- **Extraction Pipeline:**
  1.  **Date:** `NSDataDetector` extracts absolute and relative dates ("tomorrow", "next friday").
  2.  **Recurrence:** Regex matching for patterns like `every [day|week|month]` or `tous les [jours|lundis]`.
  3.  **Subtasks:** Detects bullet points (`-`, `•`) or inline lists (`Title: item1, item2`).
  4.  **Cleanup:** Removes detected metadata from the raw text to produce a clean Title.

### 2. Geofencing State Machine

Managed by `LocationManager`, utilizing `CLMonitor` for robust background execution:

```mermaid
stateDiagram-v2
    [*] --> Monitoring
    Monitoring --> Inside: Enter Region
    Inside --> Outside: Exit Region
    Outside --> Inside: Enter Region

    state Inside {
        [*] --> CheckContext
        CheckContext --> Notify: Context != Current
        Notify --> SwitchContext: User Taps / Auto
        SwitchContext --> [*]
    }

    state Outside {
        [*] --> ResetContext
        ResetContext --> [*]
    }
```

- **State Entry (`satisfied`):**
  - Checks if `Region.identifier != CurrentContext`.
  - **Action:** Updates `AppState.currentContext`, triggers `NotificationService` to send a context alert.
- **State Exit (`unsatisfied`):**
  - Checks if `Region.identifier == CurrentContext`.
  - **Action:** Resets `AppState.currentContext` to `"All"`.

### 3. Recurrence Engine

Handled by `TaskService` upon task completion:

```mermaid
sequenceDiagram
    participant User
    participant Task as TaskItem (Original)
    participant Service as TaskService
    participant DB as SwiftData

    User->>Task: Toggle Complete
    Task->>Service: handleCompletion()

    alt is Recurring
        Service->>Service: Calculate Next Date
        Service->>DB: Insert New Task (Clone)
        DB-->>Service: New ID
    end

    Service->>Task: Mark Completed
    Task-->>DB: Save
```

- **Trigger:** When `isCompleted` toggles to `true`.
- **Validation:** Checks if `recurrenceInterval` is present.
- **Calculation:** `Calendar.current.date(byAdding: Component, to: currentDueDate)`.
- **Spawn:** Creates a **new** `TaskItem` (clone) with the new `dueDate` and `isCompleted = false`. The original task remains in History.
