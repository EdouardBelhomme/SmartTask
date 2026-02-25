# Geofencing — Contextual Radar

## Overview

The **Contextual Radar** uses `CoreLocation` to automatically detect when the user enters or exits a geographic zone. The task list is then filtered based on the spatial context (Work, Home, etc.).

**Source file:** `Core/Services/LocationManager.swift` (231 lines)

---

## Internal Architecture

```mermaid
flowchart TB
    subgraph LM["LocationManager (@Observable, @MainActor)"]
        direction TB
        Props["currentLocation: CLLocation?<br/>currentContext: String?<br/>authorizationStatus: CLAuthorizationStatus<br/>savedLocations: [SavedLocation]"]
        Init["init(monitorName, startMonitoring)"]
        Save["saveLocation(name, lat, lng, radius)"]
        Del["deleteLocation(name)"]
        ReqPerm["requestPermission()"]
        CheckLoc["checkCurrentLocation()"]
        HandleEvent["handleRegionEvent(region, state)"]
    end

    subgraph Apple["🍎 CoreLocation"]
        CLManager["CLLocationManager"]
        CLMonitor["CLMonitor<br/>(iOS 17+, async)"]
        CLRegion["CLCircularRegion<br/>(legacy delegate)"]
    end

    subgraph Storage["💾 Storage"]
        UD["UserDefaults<br/>saved_locations (JSON)"]
    end

    subgraph Outputs["📡 Effects"]
        AppState["AppState.currentContext"]
        NotifSwitch["NotificationService<br/>sendContextSwitchNotification"]
        NotifTask["NotificationService<br/>sendContextTaskNotification"]
    end

    Init --> CLManager
    Init --> CLMonitor
    Save --> UD
    Save -->|"updateGeofences()"| CLMonitor
    Save -->|"updateGeofences()"| CLRegion
    CLManager -->|"didEnterRegion"| HandleEvent
    CLManager -->|"didExitRegion"| HandleEvent
    HandleEvent --> AppState
    HandleEvent --> NotifSwitch
    HandleEvent --> NotifTask

    style LM fill:#E07A5F,color:#fff
    style Apple fill:#3D405B,color:#fff
    style Outputs fill:#81B29A,color:#fff
```

---

## Dual Monitoring — Why Two Systems?

```mermaid
flowchart LR
    subgraph Modern["CLMonitor (iOS 17+)"]
        direction TB
        M1["CLMonitor.CircularGeographicCondition"]
        M2["Async: for try await event in monitor.events"]
        M3["✅ Modern API, reliable"]
    end

    subgraph Legacy["CLCircularRegion (Legacy)"]
        direction TB
        L1["CLCircularRegion + startMonitoring(for:)"]
        L2["Delegate: didEnterRegion / didExitRegion"]
        L3["✅ Background tasks + UIApplication"]
    end

    subgraph Result["Result"]
        R1["handleRegionEvent(region, state)"]
    end

    Modern --> R1
    Legacy --> R1

    style Modern fill:#E3F2FD,stroke:#1976D2
    style Legacy fill:#FFF3E0,stroke:#F57C00
    style Result fill:#81B29A,color:#fff
```

Both systems coexist to maximize reliability. The legacy delegate enables background task execution via `UIApplication.beginBackgroundTask`.

---

## Full Flow — Saving a Location

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant SV as LocationSettingsView
    participant LM as LocationManager
    participant UD as UserDefaults
    participant CLM as CLMonitor
    participant CLR as CLLocationManager

    U->>SV: Taps "Save" (Work, 48.8, 2.3, 200m)
    SV->>LM: saveLocation(name: "Work", lat, lng, radius)

    rect rgb(240, 248, 255)
        Note over LM,UD: Persistence
        LM->>LM: savedLocations.removeAll(name: "Work")
        LM->>LM: savedLocations.append(newLocation)
        LM->>UD: JSONEncoder → saved_locations
    end

    rect rgb(255, 245, 238)
        Note over LM,CLR: Geofence Update
        LM->>CLM: remove(all existing identifiers)
        LM->>CLR: stopMonitoring(all existing regions)
        LM->>CLM: add(CircularGeographicCondition, "Work")
        LM->>CLR: startMonitoring(CLCircularRegion, "Work")
    end

    rect rgb(240, 255, 240)
        Note over LM,LM: Immediate Check
        LM->>LM: checkCurrentLocation()
        LM->>CLR: manager.location → current position
        LM->>LM: distance(user, Work) <= 200m?
        alt User already inside zone
            LM->>LM: handleRegionEvent(state: .satisfied)
            LM->>LM: Immediate context switch
        end
    end
```

---

## Full Flow — Context Switch

```mermaid
sequenceDiagram
    participant iOS as 📱 iOS System
    participant CLR as CLLocationManager
    participant LM as LocationManager
    participant BG as Background Task
    participant AS as AppState
    participant NS as NotificationService
    participant SD as SwiftData
    participant TLV as TaskListView

    iOS->>CLR: User enters zone "Work"
    CLR->>LM: didEnterRegion(CLRegion "Work")
    LM->>LM: handleRegionEvent(state: .satisfied)

    rect rgb(240, 248, 255)
        Note over LM,BG: Background protection
        LM->>BG: UIApplication.beginBackgroundTask
    end

    rect rgb(255, 245, 238)
        Note over LM,NS: Context update
        LM->>AS: currentContext = "Work"
        AS->>AS: UserDefaults(App Group) → "Work"
        LM->>NS: sendContextSwitchNotification("Work")
        NS-->>iOS: 🔔 "Welcome to the office!"
    end

    rect rgb(240, 255, 240)
        Note over NS,SD: Task suggestion
        LM->>NS: sendContextTaskNotification("Work")
        NS->>SD: fetch(TaskItem, category: Work, !isCompleted)
        SD-->>NS: First Work task found
        NS-->>iOS: 🔔 "Client meeting — to do!"
    end

    LM->>BG: endBackgroundTask
    AS-->>TLV: @Observable triggers re-render
    TLV-->>TLV: Filtered list → Work tasks only
```

---

## Saved Locations

### `SavedLocation` Structure

| Property    | Type     | Description                              |
| ----------- | -------- | ---------------------------------------- |
| `id`        | `UUID`   | Unique identifier                        |
| `name`      | `String` | Location name (`"Work"`, `"Home"`, etc.) |
| `latitude`  | `Double` | GPS coordinate                           |
| `longitude` | `Double` | GPS coordinate                           |
| `radius`    | `Double` | Zone radius (in meters)                  |

**Storage:** Standard `UserDefaults`, JSON-encoded under key `"saved_locations"`.

---

## Permissions

| Level                  | Capability                          |
| ---------------------- | ----------------------------------- |
| `.authorizedWhenInUse` | Foreground geofencing only          |
| `.authorizedAlways`    | Background geofencing (recommended) |
| `.notDetermined`       | No active monitoring                |

### Manager Configuration

| Property                             | Value   | Reason                        |
| ------------------------------------ | ------- | ----------------------------- |
| `allowsBackgroundLocationUpdates`    | `true`  | Background monitoring         |
| `pausesLocationUpdatesAutomatically` | `false` | Prevents system interruptions |
