# Notifications

## Vue d'ensemble

Le `NotificationService` gère les notifications locales de SmartTask : rappels de tâches (24h, 1h, à l'échéance) et alertes contextuelles quand l'utilisateur entre dans une zone géographique.

**Fichier source :** `Core/Services/NotificationService.swift` (223 lignes)

---

## Architecture interne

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

    subgraph Apple["🍎 Frameworks Apple"]
        UNUNC["UNUserNotificationCenter"]
        UNTrigger["UNCalendarNotificationTrigger"]
        UNReq["UNNotificationRequest"]
    end

    subgraph Sources["📡 Sources de déclenchement"]
        AddTask["AddTaskView<br/>(à la création)"]
        TaskCard["TaskCard<br/>(à la complétion)"]
        LocMgr["LocationManager<br/>(entrée de zone)"]
        UserTap["Action notification<br/>(COMPLETE_ACTION)"]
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

## Cycle de vie complet des rappels

```mermaid
sequenceDiagram
    participant U as 👤 Utilisateur
    participant ATV as AddTaskView
    participant NS as NotificationService
    participant UNC as UNUserNotificationCenter
    participant iOS as 📱 iOS System

    Note over U,iOS: PROGRAMMATION
    U->>ATV: Crée tâche (dueDate = vendredi 14h)
    U->>ATV: Active reminder24h + reminderAtDeadline
    ATV->>NS: scheduleReminders(task)
    NS->>NS: cancelReminders(task) → cleanup
    NS->>NS: Calcul: jeudi 14h (24h avant)
    NS->>UNC: add(request: "task_{id}_24h",<br/>trigger: jeudi 14h)
    NS->>NS: Calcul: vendredi 14h (à l'échéance)
    NS->>UNC: add(request: "task_{id}_now",<br/>trigger: vendredi 14h)

    Note over U,iOS: DÉLIVRANCE
    iOS-->>U: 🔔 Jeudi 14h — "Réunion client dans 24h"
    iOS-->>U: 🔔 Vendredi 14h — "Réunion client — C'est maintenant !"

    Note over U,iOS: ACTION INTERACTIVE
    U->>iOS: Tap "Terminer" sur la notification
    iOS->>UNC: didReceive(COMPLETE_ACTION)
    UNC->>NS: userNotificationCenter(didReceive:)
    NS->>NS: Extract TASK_ID from userInfo
    NS->>NS: markTaskAsCompleted(id)
    NS-->>NS: task.isCompleted = true
    NS-->>NS: context.save()
    NS-->>NS: reloadAllTimelines()
```

---

## Types de notifications

### 1. Rappels de tâche

| Rappel          | Offset    | Identifiant       | Trigger                         |
| --------------- | --------- | ----------------- | ------------------------------- |
| 24 heures avant | `-86400s` | `task_{UUID}_24h` | `UNCalendarNotificationTrigger` |
| 1 heure avant   | `-3600s`  | `task_{UUID}_1h`  | `UNCalendarNotificationTrigger` |
| À l'échéance    | `0s`      | `task_{UUID}_now` | `UNCalendarNotificationTrigger` |

### 2. Alerte de changement de contexte

```mermaid
flowchart LR
    A["LocationManager<br/>didEnterRegion"] --> B["sendContextSwitchNotification"]
    B --> C["🔔 Bienvenue au bureau !<br/>Vos tâches Work sont prêtes"]
    A --> D["sendContextTaskNotification"]
    D --> E["Fetch première tâche<br/>Work non-complétée"]
    E --> F["🔔 Tâche prioritaire :<br/>Réunion client<br/>[Terminer]"]

    style C fill:#81B29A,color:#fff
    style F fill:#E07A5F,color:#fff
```

- **Identifiant :** `context_switch_{contextName}`
- **Trigger :** `nil` (immédiat)

### 3. Suggestion de tâche contextuelle

- Fetche la première tâche non-complétée de la catégorie du contexte
- Inclut le bouton `COMPLETE_ACTION` pour completion rapide
- **Identifiant :** `context_task_{contextName}_{taskId}`

---

## Système d'actions interactives

```mermaid
flowchart TD
    A["registerActions() — au démarrage"] --> B["UNNotificationAction<br/>(COMPLETE_ACTION)"]
    B --> C["UNNotificationCategory<br/>(TASK_REMINDER)"]
    C --> D["setNotificationCategories()"]

    E["Notification reçue"] --> F{Action = COMPLETE_ACTION ?}
    F -->|Oui| G["Extract TASK_ID<br/>depuis userInfo"]
    G --> H["markTaskAsCompleted(id)"]
    H --> I["context.save()"]
    I --> J["reloadAllTimelines()"]
    F -->|Non| K["Ouvrir l'app normalement"]
```

---

## Permissions

| Capability | Usage                  |
| ---------- | ---------------------- |
| `.alert`   | Affichage de bannières |
| `.sound`   | Son de notification    |
| `.badge`   | Badge sur l'icône app  |

---

## Présentation en foreground

Quand l'app est ouverte, les notifications sont affichées en bannière avec son (`.banner`, `.sound`) via le delegate `willPresent`.
