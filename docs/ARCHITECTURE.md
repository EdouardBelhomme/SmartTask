# Architecture

## Overview

SmartTask is a context-aware iOS productivity app built with **SwiftUI** and **SwiftData**. The architecture follows the **MVVM** pattern with dependency injection via a centralized container.

### Core Principles

- **Privacy First** — 100% local, zero servers, SwiftData on-device storage
- **Zero External Dependencies** — Only native Apple frameworks
- **Shared App Group** — `group.com.belhomme.SmartTask` to sync App ↔ Widget

---

## Layered Architecture

```mermaid
graph TB
    subgraph Presentation["🖥️ Presentation Layer"]
        direction LR
        TaskListView["TaskListView"]
        AddTaskView["AddTaskView"]
        TaskDetailView["TaskDetailView"]
        CalendarViews["CalendarMainView<br/>DayView / WeekView<br/>MonthView / YearView"]
        SettingsView["SettingsView"]
        OnboardingView["OnboardingView"]
        Components["TaskCard / FilterChip<br/>ProgressHeader / ConfettiView"]
    end

    subgraph Application["⚙️ Application Layer"]
        direction LR
        AppState["AppState<br/>(currentContext)"]
        AppContainer["AppContainer<br/>(DI Container)"]
        SmartTaskApp["SmartTaskApp<br/>(Entry Point)"]
    end

    subgraph Domain["🧠 Domain / Services Layer"]
        direction LR
        TaskService["TaskService<br/>(CRUD, Recurrence)"]
        NLPParser["NLPParser<br/>(3-layer Engine)"]
        LocationManager["LocationManager<br/>(Geofencing)"]
        NotificationService["NotificationService<br/>(Reminders, Alerts)"]
    end

    subgraph Infrastructure["💾 Infrastructure Layer"]
        direction LR
        SwiftData["SwiftData<br/>(ModelContainer)"]
        UserDefaults["UserDefaults<br/>(App Group)"]
        CoreLocation["CoreLocation<br/>(CLMonitor)"]
        UNNotification["UNUserNotificationCenter"]
        WidgetKit["WidgetKit<br/>(Timeline Provider)"]
    end

    subgraph DesignLayer["🎨 Design System"]
        direction LR
        AppTheme["AppTheme<br/>(4 themes)"]
        DesignSystem["DesignSystem<br/>(Liquid Glass, Fonts)"]
    end

    Presentation -->|"@Environment"| Application
    Presentation -->|"uses"| DesignLayer
    Application -->|"injects"| Domain
    Domain -->|"persists via"| Infrastructure
    Presentation -->|"calls"| Domain

    style Presentation fill:#81B29A,color:#fff
    style Application fill:#E07A5F,color:#fff
    style Domain fill:#3D405B,color:#fff
    style Infrastructure fill:#457B9D,color:#fff
    style DesignLayer fill:#F2CC8F,color:#000
```

---

## Full Lifecycle — Task Creation

This sequence diagram shows the complete flow when a user creates a task via Smart Input:

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant ATV as AddTaskView
    participant NLP as NLPParser
    participant NL as NaturalLanguage<br/>(Apple Framework)
    participant TS as TaskService
    participant SD as SwiftData<br/>(ModelContext)
    participant NS as NotificationService
    participant WK as WidgetKit

    U->>ATV: Types "Client meeting Monday 9am"
    ATV->>NLP: parse(text)

    rect rgb(240, 248, 255)
        Note over NLP,NL: 3-Layer NLP Pipeline
        NLP->>NLP: NSDataDetector → Date("Monday 9am")
        NLP->>NLP: Keyword match → "client" → Work
        NLP->>NL: NLEmbedding.distance("meeting", anchors)
        NL-->>NLP: distance < 0.7 → confirms Work
        NLP->>NLP: splitTitleAndDetails()
    end

    NLP-->>ATV: ParsedTask(title, date, category: Work)
    ATV-->>U: UI updates pickers (category, date)

    U->>ATV: Taps "Create"
    ATV->>SD: context.insert(TaskItem)
    SD-->>SD: Saves to SQLite (App Group)

    ATV->>NS: scheduleReminders(task)
    NS->>NS: UNCalendarNotificationTrigger(Mon 8am, 9am)

    ATV->>WK: reloadAllTimelines()
    WK-->>WK: Widget updated
```

---

## Full Lifecycle — Task Completion

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant TC as TaskCard
    participant TS as TaskService
    participant SD as SwiftData
    participant NS as NotificationService
    participant WK as WidgetKit

    U->>TC: Taps checkbox ✅
    TC->>TS: toggleCompletion(task, modelContext)

    rect rgb(255, 245, 238)
        Note over TS,SD: Completion Logic
        TS->>SD: task.isCompleted = true
        TS->>SD: Disables all reminders
        TS->>SD: Completes all subtasks

        alt Parent has all subtasks completed
            TS->>SD: Checks parent.subTasks.allSatisfy(\.isCompleted)
            TS->>SD: parent.isCompleted = true
        end

        alt Recurring task
            TS->>TS: calculateNextDate(dueDate + interval)
            TS->>SD: context.insert(newTask) → next occurrence
        end
    end

    TS->>SD: context.save()
    TS->>NS: cancelReminders(task)
    TS->>WK: reloadAllTimelines()
    WK-->>WK: Widget refreshed
    TC-->>U: Confetti animation 🎉
```

---

## Full Lifecycle — Geographic Context Switch

```mermaid
sequenceDiagram
    participant iOS as 📱 iOS System
    participant CL as CoreLocation<br/>(CLLocationManager)
    participant LM as LocationManager
    participant AS as AppState
    participant NS as NotificationService
    participant SD as SwiftData
    participant TLV as TaskListView

    iOS->>CL: Detects entry into CLCircularRegion("Work")
    CL->>LM: didEnterRegion(region)
    LM->>LM: handleRegionEvent(state: .satisfied)

    rect rgb(240, 255, 240)
        Note over LM,NS: Context Switch
        LM->>AS: currentContext = "Work"
        AS->>AS: UserDefaults(App Group) → persists "Work"
        LM->>NS: sendContextSwitchNotification("Work")
        NS-->>iOS: 🔔 "Welcome to the office!"
    end

    rect rgb(245, 245, 255)
        Note over NS,SD: Task Suggestion
        LM->>NS: sendContextTaskNotification("Work")
        NS->>SD: fetch(TaskItem, category == "Work", !isCompleted)
        SD-->>NS: First Work task found
        NS-->>iOS: 🔔 "Priority task: Client meeting"
    end

    AS-->>TLV: @Observable → re-render
    TLV->>TLV: Filters list → Work tasks only
    TLV-->>iOS: 👤 User sees Work tasks
```

---

## App ↔ Widget Data Flow

```mermaid
sequenceDiagram
    participant App as 📱 Main App
    participant AG as 🗂️ App Group<br/>(Shared Container)
    participant WP as 📦 Widget Provider
    participant WV as 🖼️ Widget View
    participant CI as ✅ CompleteTaskIntent

    rect rgb(240, 248, 255)
        Note over App,AG: Written by the App
        App->>AG: SwiftData → SmartTask.sqlite
        App->>AG: UserDefaults → currentContext
        App->>AG: UserDefaults → selectedTheme
    end

    rect rgb(255, 245, 238)
        Note over WP,AG: Read by the Widget
        WP->>AG: ModelContainer(url: SmartTask.sqlite)
        WP->>AG: UserDefaults → currentContext + theme
        AG-->>WP: Filtered [TaskItem] + active theme
        WP->>WP: Converts to SimpleTask (id, title, dueDate)
        WP-->>WV: SimpleEntry(tasks: [...])
    end

    WV-->>WV: Displays max 3 tasks

    rect rgb(240, 255, 240)
        Note over CI,AG: Interactive Action
        WV->>CI: Tap ✅ button → CompleteTaskIntent
        CI->>AG: ModelContainer → fetch(task.id)
        CI->>AG: task.isCompleted = true + save()
        CI->>WP: reloadAllTimelines()
        WP-->>WV: Widget updated
    end
```

---

## App Lifecycle

```mermaid
flowchart TD
    A["@main SmartTaskApp"] -->|Creates| M["ModelContainer<br/>(SwiftData + App Group)"]
    A -->|Injects| J["AppState"]
    A -->|Injects| K["AppContainer"]
    A -->|Injects| L["LocationManager"]

    A --> B{hasCompletedOnboarding?}
    B -->|No| C["OnboardingView<br/>(5 steps)"]
    B -->|Yes| D["ContentView"]
    D --> E["RootView"]
    E --> F["FloatingDock"]

    F -->|"Tab 1"| G["TaskListView<br/>+ FilterChips + ProgressHeader"]
    F -->|"Tab 2"| H["CalendarMainView<br/>Day / Week / Month / Year"]
    F -->|"+ Button"| I["AddTaskView<br/>(Sheet modal + NLP)"]

    style A fill:#E07A5F,color:#fff
    style F fill:#81B29A,color:#fff
    style M fill:#3D405B,color:#fff
    style K fill:#457B9D,color:#fff
```

### Entry Point — `SmartTaskApp.swift`

| Responsibility            | Detail                                                                                          |
| ------------------------- | ----------------------------------------------------------------------------------------------- |
| **SwiftData**             | Creates `ModelContainer` with schema `[TaskItem, UserProfile]` stored in App Group              |
| **Environment Injection** | Injects `AppState`, `AppContainer`, `LocationManager`                                           |
| **Onboarding**            | Switches between `OnboardingView` and `ContentView` via `@AppStorage("hasCompletedOnboarding")` |
| **Theme**                 | Recreates view hierarchy when theme changes (`.id(selectedTheme)`)                              |
| **Test Arguments**        | Supports `--reset-onboarding` and `--skip-onboarding` for UI tests                              |

---

## Dependency Injection

```mermaid
classDiagram
    class AppContainer {
        +locationManager: LocationManager
        +nlpParser: NLPParser
        +shared: AppContainer
    }

    class AppState {
        +currentContext: String
        +shared: AppState
        -defaults: UserDefaults
    }

    class TaskService {
        -widgetReloader: WidgetReloading
        +shared: TaskService
        +toggleCompletion(task, context)
        +completeTask(task, context)
        -spawnNextRecurringTask(from, interval, context)
    }

    class WidgetReloading {
        <<protocol>>
        +reloadAllTimelines()
    }
    class RealWidgetReloader {
        +reloadAllTimelines()
    }
    class MockWidgetReloader {
        +reloadAllTimelines()
    }

    class SmartTaskApp {
        +sharedModelContainer: ModelContainer
        -appState: AppState
        -appContainer: AppContainer
    }

    SmartTaskApp --> AppContainer : "injects via @Environment"
    SmartTaskApp --> AppState : "injects via @Environment"
    AppContainer --> LocationManager : "creates"
    AppContainer --> NLPParser : "creates"
    TaskService --> WidgetReloading : "uses"
    WidgetReloading <|.. RealWidgetReloader : "Production"
    WidgetReloading <|.. MockWidgetReloader : "CI Tests"
```

---

## Project File Tree

```
SmartTask/
├── App/
│   ├── SmartTaskApp.swift          # Entry point, ModelContainer
│   ├── AppState.swift              # Global observable state
│   ├── AppContainer.swift          # DI container
│   ├── SmartTaskWidget.swift       # WidgetKit widget
│   ├── FocusFilterIntent.swift     # Focus Mode filter
│   └── WidgetInfo.plist
├── Core/
│   ├── Models/
│   │   ├── TaskItem.swift          # Main entity (SwiftData)
│   │   └── UserProfile.swift       # User profile
│   ├── Services/
│   │   ├── NLPParser.swift         # 3-layer NLP engine
│   │   ├── LocationManager.swift   # Geofencing CLMonitor
│   │   ├── NotificationService.swift # Reminders and alerts
│   │   ├── TaskService.swift       # CRUD, recurrence, widget
│   │   ├── AddTaskIntent.swift     # Siri Shortcut
│   │   ├── CompleteTaskIntent.swift # Interactive widget action
│   │   ├── SmartTaskShortcuts.swift # App Intents catalog
│   │   └── WidgetReloader.swift    # DI protocol for tests
│   └── Extensions/
│       ├── Date+Calendar.swift     # Date extensions (startOfWeek, etc.)
│       └── CategoryStyle.swift     # Colors per category
├── DesignSystem/
│   ├── AppTheme.swift              # 4 themes (Terracotta, Ocean, Sunset, Forest)
│   └── DesignSystem.swift          # Colors, fonts, Liquid Glass, components
├── Features/
│   ├── Calendar/
│   │   ├── CalendarMainView.swift  # Container with segment picker
│   │   └── Views/
│   │       ├── DayView.swift
│   │       ├── WeekView.swift
│   │       ├── MonthView.swift
│   │       └── YearView.swift
│   ├── Navigation/
│   │   ├── RootView.swift          # Main router
│   │   └── FloatingDock.swift      # Floating navigation bar
│   ├── Onboarding/
│   │   ├── OnboardingView.swift
│   │   ├── WelcomeView.swift
│   │   ├── NotificationPermissionView.swift
│   │   ├── LocationSetupView.swift
│   │   ├── LocationDefinitionView.swift
│   │   ├── LocationPickerSheet.swift
│   │   └── WidgetTutorialView.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   └── LocationSettingsView.swift
│   ├── SmartInput/                 # (Logic integrated in AddTaskView)
│   └── TaskList/
│       ├── TaskListView.swift
│       ├── AddTaskView.swift
│       ├── TaskDetailView.swift
│       ├── CompletedTasksView.swift
│       ├── ContentView.swift       # NavigationStack wrapper
│       └── Components/
│           ├── TaskCard.swift
│           ├── FilterChip.swift
│           ├── ProgressHeaderView.swift
│           ├── HistoryPillButton.swift
│           └── ConfettiView.swift
└── Resources/
    ├── en.lproj/Localizable.strings
    └── fr.lproj/Localizable.strings
```

---

## Data Storage

| Data                | Mechanism                     | Location                                 |
| ------------------- | ----------------------------- | ---------------------------------------- |
| Tasks and profiles  | SwiftData (SQLite)            | App Group `group.com.belhomme.SmartTask` |
| Active context      | `UserDefaults`                | App Group                                |
| Selected theme      | `@AppStorage`                 | App Group                                |
| Saved locations     | `UserDefaults` (JSON encoded) | Standard                                 |
| Onboarding complete | `@AppStorage`                 | Standard                                 |
