# Settings

## Overview

The settings screen (`SettingsView`) allows configuring the visual theme, managing saved locations, and editing the user profile.

**Source files:** `Features/Settings/SettingsView.swift`, `Features/Settings/LocationSettingsView.swift`

---

## Sections

### User Profile

- Edit name (stored in `UserProfile` via SwiftData)
- Name is displayed in the `TaskListView` header

### Theme Selection

The user chooses among 4 themes. The change is immediate and global.

| Theme         | Primary   | Secondary |
| ------------- | --------- | --------- |
| 🧱 Terracotta | `#E07A5F` | `#81B29A` |
| 🌊 Ocean      | `#2A6CB5` | `#5BA4CF` |
| 🌅 Sunset     | `#E76F51` | `#E9C46A` |
| 🌲 Forest     | `#2D6A4F` | `#52B788` |

The theme is persisted in `UserDefaults` (App Group) under the key `"selectedTheme"` and read by `AppTheme.current`.

### Location Management

`LocationSettingsView` allows:

- Viewing saved locations
- Editing an existing location (opens a map)
- Deleting a location
- Adding a new location

Each modification updates geofences via `LocationManager.updateGeofences()`.

---

## Storage

| Data      | Mechanism                 | Key               |
| --------- | ------------------------- | ----------------- |
| User name | SwiftData (`UserProfile`) | —                 |
| Theme     | `@AppStorage` (App Group) | `selectedTheme`   |
| Locations | `UserDefaults` (JSON)     | `saved_locations` |
