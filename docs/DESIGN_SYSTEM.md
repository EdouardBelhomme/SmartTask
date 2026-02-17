# Design System 🎨

SmartTask features a cohesive and adaptive design system based on predefined tokens.

## Themes

The app supports 4 global themes that change the accent color and gradients throughout the UI.

| Theme                    | Color Value (Hex) | Mood               |
| :----------------------- | :---------------- | :----------------- |
| **Terracotta** (Default) | `#E07A5F`         | Warm, Earthy       |
| **Ocean**                | `#3D405B`         | Calm, Professional |
| **Forest**               | `#81B29A`         | Natural, Fresh     |
| **Sunset**               | `#F2CC8F`         | Bright, Energetic  |

> **Change Theme:** Go to `Settings > Appearance`.

## UI Components

### `TaskCard`

The primary display unit for a task.

- **Rounded Corners:** 20px.
- **Shadow:** Soft drop shadow (Radius 10, Y 5).
- **Behavior:** Swipe to delete, Tap circle to complete.

### `FilterChip`

Navigation tabs for filtering categories.

- **State:** Active (Filled with Theme Color) vs Inactive (Gray Outline).
- **Animation:** Scale effect on tap.

### `ProgressHeaderView`

The dashboard header displaying daily progress.

- **Layout:**
  - **Left:** Large Task Count + Label.
  - **Right:** History Link (Top) + Progress Ring (Bottom).
- **Style:** Card Appearance (Rounded Rect 20px, Shadow, Adaptive Background).
- **Behavior:** Tapping the right side navigates to `CompletedTasksView`.

### `ConfettiView`

Reward animation played upon task completion.

- **particles:** 50-100 confetti pieces.
- **Duration:** 2.0 seconds.

## Typography

We use the System Font (`San Francisco`) with the **Rounded** design trait for a friendly, modern feel.

- **Headers:** `.system(.title, design: .rounded).weight(.heavy)`
- **Body:** `.system(.body, design: .rounded)`
- **Detailed Text:** `.system(.caption, design: .rounded).foregroundStyle(.secondary)`
