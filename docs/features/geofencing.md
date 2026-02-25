# Geofencing — Radar Contextuel

## Vue d'ensemble

Le **Radar Contextuel** utilise `CoreLocation` pour détecter automatiquement quand l'utilisateur entre ou sort d'une zone géographique. La liste de tâches est alors filtrée selon le contexte spatial (Work, Home, etc.).

**Fichier source :** `Core/Services/LocationManager.swift` (231 lignes)

---

## Architecture interne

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

    subgraph Storage["💾 Stockage"]
        UD["UserDefaults<br/>saved_locations (JSON)"]
    end

    subgraph Outputs["📡 Effets"]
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

## Double monitoring — Pourquoi deux systèmes ?

```mermaid
flowchart LR
    subgraph Modern["CLMonitor (iOS 17+)"]
        direction TB
        M1["CLMonitor.CircularGeographicCondition"]
        M2["Async : for try await event in monitor.events"]
        M3["✅ API moderne, fiable"]
    end

    subgraph Legacy["CLCircularRegion (Legacy)"]
        direction TB
        L1["CLCircularRegion + startMonitoring(for:)"]
        L2["Delegate : didEnterRegion / didExitRegion"]
        L3["✅ Background tasks + UIApplication"]
    end

    subgraph Result["Résultat"]
        R1["handleRegionEvent(region, state)"]
    end

    Modern --> R1
    Legacy --> R1

    style Modern fill:#E3F2FD,stroke:#1976D2
    style Legacy fill:#FFF3E0,stroke:#F57C00
    style Result fill:#81B29A,color:#fff
```

Les deux systèmes coexistent pour maximiser la fiabilité. Le delegate legacy permet l'exécution de background tasks via `UIApplication.beginBackgroundTask`.

---

## Flux complet — Sauvegarde d'un lieu

```mermaid
sequenceDiagram
    participant U as 👤 Utilisateur
    participant SV as LocationSettingsView
    participant LM as LocationManager
    participant UD as UserDefaults
    participant CLM as CLMonitor
    participant CLR as CLLocationManager

    U->>SV: Tap "Sauvegarder" (Work, 48.8, 2.3, 200m)
    SV->>LM: saveLocation(name: "Work", lat, lng, radius)

    rect rgb(240, 248, 255)
        Note over LM,UD: Persistance
        LM->>LM: savedLocations.removeAll(name: "Work")
        LM->>LM: savedLocations.append(newLocation)
        LM->>UD: JSONEncoder → saved_locations
    end

    rect rgb(255, 245, 238)
        Note over LM,CLR: Mise à jour des Geofences
        LM->>CLM: remove(all existing identifiers)
        LM->>CLR: stopMonitoring(all existing regions)
        LM->>CLM: add(CircularGeographicCondition, "Work")
        LM->>CLR: startMonitoring(CLCircularRegion, "Work")
    end

    rect rgb(240, 255, 240)
        Note over LM,LM: Vérification immédiate
        LM->>LM: checkCurrentLocation()
        LM->>CLR: manager.location → position actuelle
        LM->>LM: distance(user, Work) <= 200m ?
        alt Utilisateur déjà dans la zone
            LM->>LM: handleRegionEvent(state: .satisfied)
            LM->>LM: Changement de contexte immédiat
        end
    end
```

---

## Flux complet — Changement de contexte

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

    iOS->>CLR: Utilisateur entre dans zone "Work"
    CLR->>LM: didEnterRegion(CLRegion "Work")
    LM->>LM: handleRegionEvent(state: .satisfied)

    rect rgb(240, 248, 255)
        Note over LM,BG: Protection background
        LM->>BG: UIApplication.beginBackgroundTask
    end

    rect rgb(255, 245, 238)
        Note over LM,NS: Mise à jour du contexte
        LM->>AS: currentContext = "Work"
        AS->>AS: UserDefaults(App Group) → "Work"
        LM->>NS: sendContextSwitchNotification("Work")
        NS-->>iOS: 🔔 "Bienvenue au bureau !"
    end

    rect rgb(240, 255, 240)
        Note over NS,SD: Suggestion de tâche
        LM->>NS: sendContextTaskNotification("Work")
        NS->>SD: fetch(TaskItem, category: Work, !isCompleted)
        SD-->>NS: Première tâche Work trouvée
        NS-->>iOS: 🔔 "Réunion client — à faire !"
    end

    LM->>BG: endBackgroundTask
    AS-->>TLV: @Observable déclenche re-render
    TLV-->>TLV: Liste filtrée → tâches Work uniquement
```

---

## Lieux sauvegardés

### Structure `SavedLocation`

| Propriété   | Type     | Description                            |
| ----------- | -------- | -------------------------------------- |
| `id`        | `UUID`   | Identifiant unique                     |
| `name`      | `String` | Nom du lieu (`"Work"`, `"Home"`, etc.) |
| `latitude`  | `Double` | Coordonnée GPS                         |
| `longitude` | `Double` | Coordonnée GPS                         |
| `radius`    | `Double` | Rayon de la zone (en mètres)           |

**Stockage :** `UserDefaults` standard, encodé en JSON sous la clé `"saved_locations"`.

---

## Permissions

| Niveau                 | Fonctionnalité                        |
| ---------------------- | ------------------------------------- |
| `.authorizedWhenInUse` | Geofencing en foreground uniquement   |
| `.authorizedAlways`    | Geofencing en background (recommandé) |
| `.notDetermined`       | Aucun monitoring actif                |

### Configuration du manager

| Propriété                            | Valeur  | Raison                          |
| ------------------------------------ | ------- | ------------------------------- |
| `allowsBackgroundLocationUpdates`    | `true`  | Monitoring en background        |
| `pausesLocationUpdatesAutomatically` | `false` | Evite les interruptions système |
