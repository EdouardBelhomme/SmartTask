# Data Model

## Overview

SmartTask uses **SwiftData** as its persistence layer. The SQLite database is stored in the App Group (`group.com.belhomme.SmartTask`) to be accessible by both the app and the widget.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TaskItem {
        UUID id PK "Unique, auto-generated"
        String title "Task title"
        String details "Optional description"
        Date dueDate "Due date (nullable)"
        Bool isCompleted "Completion state"
        Int priority "0=Normal, 1=High, 2=Urgent"
        Date createdAt "Creation timestamp"
        String category "Personal, Work, Shopping, Health"
        Bool reminder24h "Reminder 24h before"
        Bool reminder1h "Reminder 1h before"
        Bool reminderAtDeadline "Reminder at deadline"
        String recurrenceInterval "daily, weekly, monthly, yearly (nullable)"
        Date recurrenceEnd "Recurrence end date (nullable)"
    }

    UserProfile {
        String name "User display name"
    }

    TaskItem ||--o{ TaskItem : "subTasks (cascade delete)"
    TaskItem }o--|| TaskItem : "parentTask (inverse)"
```

---

## `TaskItem`

The central entity representing a user task.

### Properties

| Property             | Type      | Default      | Description                                    |
| -------------------- | --------- | ------------ | ---------------------------------------------- |
| `id`                 | `UUID`    | Auto         | Unique identifier (`@Attribute(.unique)`)      |
| `title`              | `String`  | `""`         | Title displayed in the list                    |
| `details`            | `String`  | `""`         | Additional notes                               |
| `dueDate`            | `Date?`   | `nil`        | Due date                                       |
| `isCompleted`        | `Bool`    | `false`      | Task completed                                 |
| `priority`           | `Int`     | `0`          | Priority level                                 |
| `createdAt`          | `Date`    | `Date()`     | Creation timestamp                             |
| `category`           | `String`  | `"Personal"` | Contextual category                            |
| `reminder24h`        | `Bool`    | `false`      | Notification 24h before                        |
| `reminder1h`         | `Bool`    | `false`      | Notification 1h before                         |
| `reminderAtDeadline` | `Bool`    | `false`      | Notification at deadline                       |
| `recurrenceInterval` | `String?` | `nil`        | `"daily"`, `"weekly"`, `"monthly"`, `"yearly"` |
| `recurrenceEnd`      | `Date?`   | `nil`        | Recurrence end date                            |

### Relationships

| Relationship | Type         | Rule                  | Description    |
| ------------ | ------------ | --------------------- | -------------- |
| `subTasks`   | `[TaskItem]` | Cascade delete        | Child subtasks |
| `parentTask` | `TaskItem?`  | Inverse of `subTasks` | Parent task    |

---

## Full Task Lifecycle

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant ATV as AddTaskView
    participant NLP as NLPParser
    participant SD as SwiftData
    participant TS as TaskService
    participant NS as NotificationService
    participant WK as WidgetKit

    Note over U,WK: 1. CREATION
    U->>ATV: Types natural language text
    ATV->>NLP: parse(text)
    NLP-->>ATV: ParsedTask (title, date, category, recurrence)
    U->>ATV: Confirms creation
    ATV->>SD: context.insert(TaskItem)
    ATV->>NS: scheduleReminders(task)
    ATV->>WK: reloadAllTimelines()

    Note over U,WK: 2. REMINDERS
    NS-->>U: 🔔 Notification 24h before
    NS-->>U: 🔔 Notification 1h before
    NS-->>U: 🔔 Notification at deadline

    Note over U,WK: 3. COMPLETION
    U->>TS: Taps checkbox
    TS->>SD: task.isCompleted = true
    TS->>SD: Propagates to subtasks
    TS->>NS: cancelReminders(task)

    alt Recurring task
        TS->>TS: calculateNextDate()
        TS->>SD: insert(next occurrence)
    end

    TS->>WK: reloadAllTimelines()

    Note over U,WK: 4. DELETION
    U->>SD: context.delete(task)
    SD->>SD: Cascade → deletes subtasks
```

---

## Parent-Child Behavior

```mermaid
flowchart TD
    A["Complete a subtask"] --> B{All subtasks completed?}
    B -->|Yes| C["Parent auto-completed"]
    C --> D{Parent has recurrence?}
    D -->|Yes| E["Spawn next occurrence"]
    D -->|No| F["Done"]
    B -->|No| F

    G["Uncomplete a subtask"] --> H["Parent automatically uncompleted"]

    I["Complete a parent"] --> J["All subtasks completed"]
    K["Uncomplete a parent"] --> L["All subtasks uncompleted"]

    style C fill:#81B29A,color:#fff
    style E fill:#E07A5F,color:#fff
    style H fill:#F2CC8F,color:#000
```

---

## `UserProfile`

Simple entity for user data.

| Property | Type     | Default | Description                  |
| -------- | -------- | ------- | ---------------------------- |
| `name`   | `String` | `""`    | Name displayed in the header |

---

## `TaskService` — Business Logic

```mermaid
flowchart TD
    subgraph toggleCompletion["toggleCompletion(task, context)"]
        A["Toggle isCompleted"] --> B{Completed?}
        B -->|Yes| C["Disable reminders"]
        C --> D["Complete subtasks"]
        D --> E{Parent exists?}
        E -->|Yes| F{All subtasks done?}
        F -->|Yes| G["Complete parent"]
        G --> H{Parent recurring?}
        H -->|Yes| I["spawn next"]
        E -->|No| J{Task recurring?}
        J -->|Yes| I
        B -->|No| K["Uncomplete subtasks"]
        K --> L{Parent completed?}
        L -->|Yes| M["Uncomplete parent"]
    end

    I --> N["context.save()"]
    F -->|No| N
    J -->|No| N
    H -->|No| N
    L -->|No| N
    M --> N
    N --> O["reloadAllTimelines()"]
```

### Recurrence — `spawnNextRecurringTask`

When a recurring task is completed, `TaskService` automatically creates a new identical task at the next due date:

| Interval  | Calculation         |
| --------- | ------------------- |
| `daily`   | `dueDate + 1 day`   |
| `weekly`  | `dueDate + 7 days`  |
| `monthly` | `dueDate + 1 month` |
| `yearly`  | `dueDate + 1 year`  |

Recurrence automatically stops if `recurrenceEnd` is exceeded.

---

## ModelContainer Initialization

```mermaid
flowchart TD
    A["SmartTaskApp.init"] --> B["Schema([TaskItem, UserProfile])"]
    B --> C["containerURL(App Group)"]
    C --> D{Directory exists?}
    D -->|No| E["createDirectory()"]
    D -->|Yes| F["storeURL = group/SmartTask.sqlite"]
    E --> F
    F --> G["ModelConfiguration(url: storeURL)"]
    G --> H["ModelContainer(for: schema)"]
    H --> I["Injected via .modelContainer()"]

    style A fill:#E07A5F,color:#fff
    style H fill:#3D405B,color:#fff
```
