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
