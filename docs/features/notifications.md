# Notifications

## Overview

The `NotificationService` manages SmartTask's local notifications: task reminders (24h, 1h, at deadline) and contextual alerts when the user enters a geographic zone.

**Source file:** `Core/Services/NotificationService.swift` (223 lines)

---

## Internal Architecture

```mermaid
flowchart TB
    subgraph NS["NotificationService (Singleton)"]
        direction TB
        Init["init() → registerActions()"]
        Perm["requestPermission()"]
        Sched["scheduleReminders(for:)"]
        Cancel["cancelReminders(for:)"]
        CtxSwitch["sendContextSwitchNotification()"]
        CtxTask["sendContextTaskNotification()"]
        Mark["markTaskAsCompleted(id:)"]
    end

    subgraph Apple["🍎 Apple Frameworks"]
        UNUNC["UNUserNotificationCenter"]
        UNTrigger["UNCalendarNotificationTrigger"]
        UNReq["UNNotificationRequest"]
    end

    subgraph Sources["📡 Trigger Sources"]
        AddTask["AddTaskView<br/>(on creation)"]
        TaskCard["TaskCard<br/>(on completion)"]
        LocMgr["LocationManager<br/>(zone entry)"]
        UserTap["Notification action<br/>(COMPLETE_ACTION)"]
    end

    AddTask -->|"scheduleReminders"| Sched
    TaskCard -->|"cancelReminders"| Cancel
    LocMgr -->|"context switch"| CtxSwitch
    LocMgr -->|"task suggestion"| CtxTask
    UserTap -->|"didReceive"| Mark

    Sched --> UNTrigger
    UNTrigger --> UNReq
    UNReq --> UNUNC
    Cancel --> UNUNC
    CtxSwitch --> UNUNC
    CtxTask --> UNUNC

    style NS fill:#E07A5F,color:#fff
    style Apple fill:#3D405B,color:#fff
```

---

## Full Reminder Lifecycle

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant ATV as AddTaskView
    participant NS as NotificationService
    participant UNC as UNUserNotificationCenter
    participant iOS as 📱 iOS System

    Note over U,iOS: SCHEDULING
    U->>ATV: Creates task (dueDate = Friday 2pm)
    U->>ATV: Enables reminder24h + reminderAtDeadline
    ATV->>NS: scheduleReminders(task)
    NS->>NS: cancelReminders(task) → cleanup
    NS->>NS: Calculate: Thursday 2pm (24h before)
    NS->>UNC: add(request: "task_{id}_24h",<br/>trigger: Thursday 2pm)
    NS->>NS: Calculate: Friday 2pm (at deadline)
    NS->>UNC: add(request: "task_{id}_now",<br/>trigger: Friday 2pm)

    Note over U,iOS: DELIVERY
    iOS-->>U: 🔔 Thursday 2pm — "Client meeting in 24h"
    iOS-->>U: 🔔 Friday 2pm — "Client meeting — It's now!"

    Note over U,iOS: INTERACTIVE ACTION
    U->>iOS: Taps "Complete" on notification
    iOS->>UNC: didReceive(COMPLETE_ACTION)
    UNC->>NS: userNotificationCenter(didReceive:)
    NS->>NS: Extract TASK_ID from userInfo
    NS->>NS: markTaskAsCompleted(id)
    NS-->>NS: task.isCompleted = true
    NS-->>NS: context.save()
    NS-->>NS: reloadAllTimelines()
```

---

## Notification Types

### 1. Task Reminders

| Reminder        | Offset    | Identifier        | Trigger                         |
| --------------- | --------- | ----------------- | ------------------------------- |
| 24 hours before | `-86400s` | `task_{UUID}_24h` | `UNCalendarNotificationTrigger` |
| 1 hour before   | `-3600s`  | `task_{UUID}_1h`  | `UNCalendarNotificationTrigger` |
| At deadline     | `0s`      | `task_{UUID}_now` | `UNCalendarNotificationTrigger` |

### 2. Context Switch Alert

```mermaid
flowchart LR
    A["LocationManager<br/>didEnterRegion"] --> B["sendContextSwitchNotification"]
    B --> C["🔔 Welcome to the office!<br/>Your Work tasks are ready"]
    A --> D["sendContextTaskNotification"]
    D --> E["Fetch first non-completed<br/>Work task"]
    E --> F["🔔 Priority task:<br/>Client meeting<br/>[Complete]"]

    style C fill:#81B29A,color:#fff
    style F fill:#E07A5F,color:#fff
```

- **Identifier:** `context_switch_{contextName}`
- **Trigger:** `nil` (immediate)

### 3. Contextual Task Suggestion

- Fetches the first non-completed task in the context's category
- Includes `COMPLETE_ACTION` button for quick completion
- **Identifier:** `context_task_{contextName}_{taskId}`

---

## Interactive Actions System

```mermaid
flowchart TD
    A["registerActions() — at launch"] --> B["UNNotificationAction<br/>(COMPLETE_ACTION)"]
    B --> C["UNNotificationCategory<br/>(TASK_REMINDER)"]
    C --> D["setNotificationCategories()"]

    E["Notification received"] --> F{Action = COMPLETE_ACTION?}
    F -->|Yes| G["Extract TASK_ID<br/>from userInfo"]
    G --> H["markTaskAsCompleted(id)"]
    H --> I["context.save()"]
    I --> J["reloadAllTimelines()"]
    F -->|No| K["Open app normally"]
```

---

## Permissions

| Capability | Usage              |
| ---------- | ------------------ |
| `.alert`   | Banner display     |
| `.sound`   | Notification sound |
| `.badge`   | App icon badge     |

---

## Foreground Presentation

When the app is open, notifications are displayed as banners with sound (`.banner`, `.sound`) via the `willPresent` delegate.
