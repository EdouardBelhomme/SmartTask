# Design System

## Overview

SmartTask's design system is built on **dynamic themes**, **semantic colors**, **rounded typography**, and the **Liquid Glass** effect from iOS 26.

**Source files:** `DesignSystem/AppTheme.swift`, `DesignSystem/DesignSystem.swift`

---

## Themes

4 available themes, each defining a complete color palette:

```mermaid
graph LR
    subgraph Terracotta
        T1["Primary #E07A5F"]
        T2["Secondary #81B29A"]
        T3["Work #3D405B"]
        T4["Shopping #F2CC8F"]
    end

    subgraph Ocean
        O1["Primary #2A6CB5"]
        O2["Secondary #5BA4CF"]
        O3["Work #1D3557"]
        O4["Shopping #A8DADC"]
    end

    subgraph Sunset
        S1["Primary #E76F51"]
        S2["Secondary #E9C46A"]
        S3["Work #264653"]
        S4["Shopping #F4A261"]
    end

    subgraph Forest
        F1["Primary #2D6A4F"]
        F2["Secondary #52B788"]
        F3["Work #1B4332"]
        F4["Shopping #D8F3DC"]
    end

    style T1 fill:#E07A5F,color:#fff
    style O1 fill:#2A6CB5,color:#fff
    style S1 fill:#E76F51,color:#fff
    style F1 fill:#2D6A4F,color:#fff
```

### Category Colors

| Category     | Mapping                                   |
| ------------ | ----------------------------------------- |
| **Work**     | `AppTheme.work` — dark/neutral color      |
| **Personal** | `AppTheme.personal` → alias for `primary` |
| **Shopping** | `AppTheme.shopping` — light/accent color  |
| **Health**   | `AppTheme.health` → alias for `secondary` |

### Accessing Colors

```swift
Color.Brand.primary    // Active theme primary color
Color.Brand.secondary  // Secondary color
Color.Brand.work       // Work category
Color.Brand.shopping   // Shopping category
Color.Gradients.primary // LinearGradient topLeading→bottomTrailing
```

---

## Adaptive Backgrounds

| Property          | Light Mode                         | Dark Mode             |
| ----------------- | ---------------------------------- | --------------------- |
| `lightBackground` | Pastel tint from theme             | —                     |
| `darkBackground`  | —                                  | Black or tinted black |
| `offWhite`        | `systemGroupedBackground`          | `systemGray6`         |
| `cardBackground`  | `secondarySystemGroupedBackground` | `systemGray5`         |

---

## Typography

System `.rounded` font used throughout the app:

| Token             | Style                      |
| ----------------- | -------------------------- |
| `Font.App.title`  | `.title` rounded bold      |
| `Font.App.title2` | `.title2` rounded semibold |
| `Font.App.title3` | `.title3` rounded semibold |
| `Font.App.body`   | `.body` rounded            |

---

## Liquid Glass (iOS 26)

Native translucent effect applied via ViewModifiers:

### `LiquidGlass`

```swift
.liquidGlass(cornerRadius: 24, tint: .clear)
```

Applies `.glassEffect(.regular)` with `RoundedRectangle` clip.

### `AdaptiveCardBackground`

```swift
.cardStyle()
```

Applies `.glassEffect(.regular.interactive(true))` with `cornerRadius: 24`.

### `.adaptiveBackground()`

Applies the active theme background based on the color scheme.

---

## UI Components

### `TaskCard`

Main card for displaying a task in lists.

| Element           | Description                                     |
| ----------------- | ----------------------------------------------- |
| Circular checkbox | Colored by category                             |
| Title             | `.headline` rounded, strikethrough if completed |
| Due date          | Formatted, red if overdue                       |
| Swipe-to-delete   | Deletion gesture                                |

### `FilterChip`

Category filter chip in the `TaskListView` header.

| State      | Style                                       |
| ---------- | ------------------------------------------- |
| Selected   | Background `category.color`, white text     |
| Unselected | Background `cardBackground`, secondary text |

### `ProgressHeaderView`

Header with greeting, task counter, and progress ring.

### `HistoryPillButton`

Discreet capsule to navigate to `CompletedTasksView`.

### `ConfettiView`

Confetti animation triggered when all tasks are completed.

### `FloatingDock`

Floating navigation bar at the bottom of the screen with Liquid Glass.

| Button   | Icon                | Action        |
| -------- | ------------------- | ------------- |
| Tasks    | `checklist.checked` | Tab TaskList  |
| +        | `plus`              | Sheet AddTask |
| Calendar | `calendar`          | Tab Calendar  |

---

## `PrimaryButtonStyle`

Primary button style used in onboarding and forms:

- Background `Color.Brand.primary`
- Rounded corners `20pt`
- Spring animation on tap
- Colored shadow
