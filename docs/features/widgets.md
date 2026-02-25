# Widgets & App Intents

## Overview

SmartTask provides a **Home Screen widget** via WidgetKit that displays the next 3 non-completed tasks with an interactive completion action.

**Source file:** `App/SmartTaskWidget.swift` (193 lines)

---

## Widget Architecture

```mermaid
flowchart TD
    A["SmartTaskWidget"] --> B["Provider (TimelineProvider)"]
    B --> C["fetchTasks()"]
    C --> D["ModelContainer via App Group"]
    D --> E["Fetch non-completed TaskItems"]
    E --> F["Filter by active context"]
    F --> G["Convert to SimpleTask"]
    G --> H["SimpleEntry (Timeline)"]
    H --> I["SmartTaskWidgetEntryView"]

    I --> J["CompleteTaskIntent button"]
    J --> K["Completes the task"]
    K --> L["reloadAllTimelines()"]

    style A fill:#E07A5F,color:#fff
    style J fill:#81B29A,color:#fff
```

---

## Timeline Provider

| Method             | Purpose                             |
| ------------------ | ----------------------------------- |
| `placeholder(in:)` | Empty entry for preview             |
| `getSnapshot(in:)` | Empty entry for widget gallery      |
| `getTimeline(in:)` | Fetches real tasks, policy `.atEnd` |

### `fetchTasks()`

1. Opens `ModelContainer` via App Group (`group.com.belhomme.SmartTask`)
2. Fetches all non-completed `TaskItem`s, sorted by `dueDate` then `createdAt`
3. Filters by active context read from `UserDefaults`
4. Excludes subtasks (`parentTask == nil`)
5. Converts to `SimpleTask` (lightweight struct with `id`, `title`, `dueDate`)

---

## Widget View

| Element         | Description                                                     |
| --------------- | --------------------------------------------------------------- |
| **Header**      | Sparkle icon + "SmartTask" colored by active theme              |
| **List**        | Max 3 tasks with title, time, and completion button             |
| **Empty state** | Localized "widget_empty_state" message                          |
| **Background**  | Adaptive gradient (theme + dark mode) via `containerBackground` |
| **Families**    | `.systemSmall`, `.systemMedium`                                 |

---

## App Intents

### `CompleteTaskIntent`

Interactive action from the widget that completes a task.

| Property | Type            | Description                        |
| -------- | --------------- | ---------------------------------- |
| `taskId` | `String` (UUID) | Identifier of the task to complete |

**Flow:**

1. Opens `ModelContainer` via App Group
2. Finds the task by UUID
3. Marks as completed + completes all subtasks
4. Saves context and reloads timelines

### `AddTaskIntent`

Siri shortcut to create a task.

| Property   | Type      | Description                      |
| ---------- | --------- | -------------------------------- |
| `title`    | `String?` | Task title (default: "New task") |
| `category` | `String?` | Category (default: "Personal")   |

**Behavior:** Opens the app (`openAppWhenRun = true`), inserts the task into the `ModelContext`.

### `SmartTaskShortcuts`

Shortcuts catalog exposed to the system for Siri and Spotlight.

---

## App ↔ Widget Data Sharing

```mermaid
flowchart LR
    A["Main App"] -->|"Write"| B["App Group SQLite"]
    C["Widget"] -->|"Read"| B
    A -->|"Write"| D["UserDefaults App Group"]
    C -->|"Read"| D

    D -->|"Active context"| E["currentContext"]
    D -->|"Theme"| F["selectedTheme"]

    style B fill:#3D405B,color:#fff
    style D fill:#81B29A,color:#fff
```
