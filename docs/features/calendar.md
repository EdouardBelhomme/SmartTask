# Calendar

## Overview

The integrated calendar provides **4 views** (Day, Week, Month, Year) accessible via a segment picker in `CalendarMainView`. Each view displays tasks relevant to its time range, grouped by day, with overdue tasks at the bottom.

---

## View Hierarchy

```mermaid
flowchart TD
    A["CalendarMainView<br/>(Segment Picker)"] -->|"Day"| B["DayView"]
    A -->|"Week"| C["WeekView"]
    A -->|"Month"| D["MonthView"]
    A -->|"Year"| E["YearView"]

    B --> F["Navigation ← →<br/>Day task list"]
    C --> G["7-day grid<br/>+ weekTasksView"]
    D --> H["Month grid with dots<br/>+ monthTasksView"]
    E --> I["12 mini-months<br/>+ yearTasksView"]

    G --> J["daySectionView(date, tasks)"]
    H --> J
    I --> K["monthSectionView(month, days)"]
    K --> J

    J --> L["TaskCard + NavigationLink<br/>→ TaskDetailView"]

    style A fill:#E07A5F,color:#fff
    style J fill:#81B29A,color:#fff
    style L fill:#3D405B,color:#fff
```

---

## Rendering Lifecycle

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant CVM as CalendarMainView
    participant WV as WeekView
    participant SD as SwiftData
    participant TC as TaskCard
    participant TS as TaskService

    U->>CVM: Selects "Week"
    CVM->>WV: Displays WeekView(currentWeek)

    rect rgb(240, 248, 255)
        Note over WV,SD: Loading tasks
        WV->>WV: currentWeek.daysInWeek() → [7 dates]
        loop For each day
            WV->>SD: @Query tasks
            WV->>WV: tasksForDate(day) → filter by isSameDay + !isCompleted
        end
    end

    rect rgb(255, 245, 238)
        Note over WV,WV: Organizing sections
        WV->>WV: Separate futureDays and pastDays
        WV->>WV: futureDays.forEach → daySectionView
        WV->>WV: pastDays.forEach → "OVERDUE" section (red)
    end

    WV-->>U: Displays sections grouped by day
    U->>TC: Taps checkbox on a task
    TC->>TS: toggleCompletion(task, modelContext)
    TS-->>WV: @Query auto-refreshes
```

---

## Detailed Filtering Logic

```mermaid
flowchart TD
    A["@Query var tasks: [TaskItem]"] --> B["tasksForDate(date)"]
    B --> C{dueDate != nil?}
    C -->|No| D["❌ Excluded"]
    C -->|Yes| E{isCompleted?}
    E -->|Yes| D
    E -->|No| F{dueDate.isSameDay(date)?}
    F -->|No| D
    F -->|Yes| G["✅ Included"]

    G --> H["Sort by time (dueDate)"]
    H --> I{dueDate < now and not today?}
    I -->|Yes| J["📍 Placed at bottom (overdue)"]
    I -->|No| K["📍 Placed at top (current/future)"]

    style G fill:#81B29A,color:#fff
    style J fill:#E07A5F,color:#fff
    style K fill:#457B9D,color:#fff
```

---

## Detailed Views

### DayView

```mermaid
flowchart LR
    subgraph DayView["DayView"]
        Nav["← Prev | Date | Next →"]
        Header["Header: Today / formatted date"]
        List["Day task list<br/>(sorted, overdue at bottom)"]
        Empty["Empty state if no tasks"]
    end

    Nav --> Header --> List
    List -->|"If empty"| Empty
```

| Element        | Description                                    |
| -------------- | ---------------------------------------------- |
| **Navigation** | ← → arrows to change day                       |
| **Header**     | "Today" or full formatted date                 |
| **List**       | Day tasks sorted, overdue at bottom            |
| **Filtering**  | `tasksForDate()`: `isSameDay` + `!isCompleted` |

### WeekView

```mermaid
flowchart TD
    subgraph WeekView["WeekView"]
        Nav["← Prev | Week | Next →"]
        Grid["7-day grid (selectable)"]
        Future["📗 Future + today sections"]
        Past["📕 OVERDUE section (past days)"]
        Empty["Empty state"]
    end

    Nav --> Grid
    Grid --> Future
    Grid --> Past
    Future -->|"If all empty"| Empty
```

### MonthView

```mermaid
flowchart TD
    subgraph MonthView["MonthView"]
        Nav["← Prev | Month Year | Next →"]
        WeekHeader["M T W T F S S"]
        Grid["Month grid<br/>(colored dots by category)"]
        Future["📗 Future day sections"]
        Past["📕 OVERDUE section"]
    end

    Nav --> WeekHeader --> Grid
    Grid --> Future
    Grid --> Past
```

### YearView

```mermaid
flowchart TD
    subgraph YearView["YearView"]
        Nav["← Prev | 2026 | Next →"]
        MiniMonths["12 mini-months (3×4 grid)<br/>dots per day"]
        FutureMonths["📗 Future month sections<br/>(each month → daySectionView per day)"]
        PastMonths["📕 Past month sections"]
    end

    Nav --> MiniMonths
    MiniMonths --> FutureMonths
    MiniMonths --> PastMonths
```

---

## Shared Components

### `daySectionView(date:tasks:)`

Reusable component (WeekView, MonthView, YearView):

| Element       | Description                                          |
| ------------- | ---------------------------------------------------- |
| **Header**    | Day name — red if past, gray if future               |
| **Content**   | `ForEach(tasks)` → `TaskCard` with `NavigationLink`  |
| **Action**    | Toggle completion via `TaskService.toggleCompletion` |
| **Reminders** | Cancel/schedule via `NotificationService`            |

### Visual Indicators (dots)

In the Month and Year grids, each day displays colored dots corresponding to the categories of non-completed tasks for that day.

---

## Date Extensions Used

| Extension        | Purpose                        |
| ---------------- | ------------------------------ |
| `startOfDay`     | Start of day for comparisons   |
| `startOfWeek`    | First day of the week          |
| `startOfMonth`   | First day of the month         |
| `daysInWeek()`   | Array of 7 days in the week    |
| `daysInMonth()`  | Array of all days in the month |
| `isSameDay(as:)` | Calendar day comparison        |
| `isToday`        | Shortcut for current day       |
