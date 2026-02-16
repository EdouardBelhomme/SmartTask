# API Reference 📚

Technical documentation for Core Services and Data Models.

## Models (Core/Models/)

### `TaskItem`

The central entity representing a user task.

- `id: UUID`: Unique identifier.
- `title: String`: The main text of the task.
- `dueDate: Date?`: Optional deadline.
- `isCompleted: Bool`: Completion status.
- `category: String`: Use raw string values ("Personal", "Work", "Shopping", "Health").
- `recurrenceInterval: String?`: Recurrence rule ("Daily", "Weekly").

### `UserProfile`

Stores user-specific settings.

- `name: String`: User's display name.
- `hasCompletedOnboarding: Bool`: Flag to skip intro screens.

## Services (Core/Services/)

### `TaskService`

Singleton managing CRUD operations.

- `static let shared`: Shared instance.
- `func toggleCompletion(_ task: TaskItem, in context: ModelContext)`: Toggles status and handles recurrence spawning.
- `func delete(_ task: TaskItem, in context: ModelContext)`: Deletes task and cancels notifications.

### `NotificationService`

Wrapper around `UNUserNotificationCenter`.

- `func requestAuthorization()`: Asks user for permission.
- `func scheduleReminders(for task: TaskItem)`: Schedules local notifications (24h before, 1h before, at deadline).
- `func cancelReminders(for task: TaskItem)`: Removes pending notifications.

### `LocationManager`

Handles Geofencing and User Location.

- `var userLocation: CLLocation?`: Current position.
- `func startMonitoring(region: CLCircularRegion)`: Starts low-power background monitoring.
- `func stopMonitoring(region: CLCircularRegion)`: Stops monitoring.
