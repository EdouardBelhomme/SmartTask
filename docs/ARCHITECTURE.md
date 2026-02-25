# Architecture

## Vue d'ensemble

SmartTask est une application iOS contextuelle de productivité construite avec **SwiftUI** et **SwiftData**. L'architecture suit le pattern **MVVM** avec injection de dépendances via un conteneur centralisé.

### Principes fondamentaux

- **Privacy First** — 100% local, zéro serveur, données SwiftData sur l'appareil
- **Zéro dépendance externe** — Uniquement les frameworks Apple natifs
- **App Group partagé** — `group.com.belhomme.SmartTask` pour synchroniser App ↔ Widget

---

## Architecture en couches

```mermaid
graph TB
    subgraph Presentation["🖥️ Presentation Layer"]
        direction LR
        TaskListView["TaskListView"]
        AddTaskView["AddTaskView"]
        TaskDetailView["TaskDetailView"]
        CalendarViews["CalendarMainView<br/>DayView / WeekView<br/>MonthView / YearView"]
        SettingsView["SettingsView"]
        OnboardingView["OnboardingView"]
        Components["TaskCard / FilterChip<br/>ProgressHeader / ConfettiView"]
    end

    subgraph Application["⚙️ Application Layer"]
        direction LR
        AppState["AppState<br/>(currentContext)"]
        AppContainer["AppContainer<br/>(DI Container)"]
        SmartTaskApp["SmartTaskApp<br/>(Entry Point)"]
    end

    subgraph Domain["🧠 Domain / Services Layer"]
        direction LR
        TaskService["TaskService<br/>(CRUD, Récurrence)"]
        NLPParser["NLPParser<br/>(3-layer Engine)"]
        LocationManager["LocationManager<br/>(Geofencing)"]
        NotificationService["NotificationService<br/>(Rappels, Alertes)"]
    end

    subgraph Infrastructure["💾 Infrastructure Layer"]
        direction LR
        SwiftData["SwiftData<br/>(ModelContainer)"]
        UserDefaults["UserDefaults<br/>(App Group)"]
        CoreLocation["CoreLocation<br/>(CLMonitor)"]
        UNNotification["UNUserNotificationCenter"]
        WidgetKit["WidgetKit<br/>(Timeline Provider)"]
    end

    subgraph DesignLayer["🎨 Design System"]
        direction LR
        AppTheme["AppTheme<br/>(4 thèmes)"]
        DesignSystem["DesignSystem<br/>(Liquid Glass, Fonts)"]
    end

    Presentation -->|"@Environment"| Application
    Presentation -->|"utilise"| DesignLayer
    Application -->|"injecte"| Domain
    Domain -->|"persiste via"| Infrastructure
    Presentation -->|"appelle"| Domain

    style Presentation fill:#81B29A,color:#fff
    style Application fill:#E07A5F,color:#fff
    style Domain fill:#3D405B,color:#fff
    style Infrastructure fill:#457B9D,color:#fff
    style DesignLayer fill:#F2CC8F,color:#000
```

---

## Cycle de vie complet — Création d'une tâche

Ce diagramme de séquence montre le parcours complet quand un utilisateur crée une tâche via le Smart Input :

```mermaid
sequenceDiagram
    participant U as 👤 Utilisateur
    participant ATV as AddTaskView
    participant NLP as NLPParser
    participant NL as NaturalLanguage<br/>(Apple Framework)
    participant TS as TaskService
    participant SD as SwiftData<br/>(ModelContext)
    participant NS as NotificationService
    participant WK as WidgetKit

    U->>ATV: Saisit "Réunion client lundi 9h"
    ATV->>NLP: parse(text)

    rect rgb(240, 248, 255)
        Note over NLP,NL: Pipeline NLP 3 couches
        NLP->>NLP: NSDataDetector → Date("lundi 9h")
        NLP->>NLP: Keyword match → "client" → Work
        NLP->>NL: NLEmbedding.distance("réunion", anchors)
        NL-->>NLP: distance < 0.7 → confirme Work
        NLP->>NLP: splitTitleAndDetails()
    end

    NLP-->>ATV: ParsedTask(title, date, category: Work)
    ATV-->>U: UI met à jour les pickers (catégorie, date)

    U->>ATV: Tap "Créer"
    ATV->>SD: context.insert(TaskItem)
    SD-->>SD: Sauvegarde SQLite (App Group)

    ATV->>NS: scheduleReminders(task)
    NS->>NS: UNCalendarNotificationTrigger(lundi 8h, 9h)

    ATV->>WK: reloadAllTimelines()
    WK-->>WK: Widget mis à jour
```

---

## Cycle de vie complet — Complétion d'une tâche

```mermaid
sequenceDiagram
    participant U as 👤 Utilisateur
    participant TC as TaskCard
    participant TS as TaskService
    participant SD as SwiftData
    participant NS as NotificationService
    participant WK as WidgetKit

    U->>TC: Tap checkbox ✅
    TC->>TS: toggleCompletion(task, modelContext)

    rect rgb(255, 245, 238)
        Note over TS,SD: Logique de complétion
        TS->>SD: task.isCompleted = true
        TS->>SD: Désactive tous les rappels
        TS->>SD: Complète toutes les sous-tâches

        alt Parent a des sous-tâches terminées
            TS->>SD: Vérifie parent.subTasks.allSatisfy(\.isCompleted)
            TS->>SD: parent.isCompleted = true
        end

        alt Tâche récurrente
            TS->>TS: calculateNextDate(dueDate + interval)
            TS->>SD: context.insert(newTask) → prochaine occurrence
        end
    end

    TS->>SD: context.save()
    TS->>NS: cancelReminders(task)
    TS->>WK: reloadAllTimelines()
    WK-->>WK: Widget rafraîchi
    TC-->>U: Animation confetti 🎉
```

---

## Cycle de vie complet — Changement de contexte géographique

```mermaid
sequenceDiagram
    participant iOS as 📱 iOS System
    participant CL as CoreLocation<br/>(CLLocationManager)
    participant LM as LocationManager
    participant AS as AppState
    participant NS as NotificationService
    participant SD as SwiftData
    participant TLV as TaskListView

    iOS->>CL: Détecte entrée dans CLCircularRegion("Work")
    CL->>LM: didEnterRegion(region)
    LM->>LM: handleRegionEvent(state: .satisfied)

    rect rgb(240, 255, 240)
        Note over LM,NS: Changement de contexte
        LM->>AS: currentContext = "Work"
        AS->>AS: UserDefaults(App Group) → persiste "Work"
        LM->>NS: sendContextSwitchNotification("Work")
        NS-->>iOS: 🔔 "Bienvenue au bureau !"
    end

    rect rgb(245, 245, 255)
        Note over NS,SD: Suggestion de tâche
        LM->>NS: sendContextTaskNotification("Work")
        NS->>SD: fetch(TaskItem, category == "Work", !isCompleted)
        SD-->>NS: Première tâche Work
        NS-->>iOS: 🔔 "Tâche prioritaire : Réunion client"
    end

    AS-->>TLV: @Observable → re-render
    TLV->>TLV: Filtre la liste → tâches Work uniquement
    TLV-->>iOS: 👤 Utilisateur voit ses tâches Work
```

---

## Flux de données App ↔ Widget

```mermaid
sequenceDiagram
    participant App as 📱 App Principale
    participant AG as 🗂️ App Group<br/>(Shared Container)
    participant WP as 📦 Widget Provider
    participant WV as 🖼️ Widget View
    participant CI as ✅ CompleteTaskIntent

    rect rgb(240, 248, 255)
        Note over App,AG: Écriture par l'App
        App->>AG: SwiftData → SmartTask.sqlite
        App->>AG: UserDefaults → currentContext
        App->>AG: UserDefaults → selectedTheme
    end

    rect rgb(255, 245, 238)
        Note over WP,AG: Lecture par le Widget
        WP->>AG: ModelContainer(url: SmartTask.sqlite)
        WP->>AG: UserDefaults → currentContext + theme
        AG-->>WP: [TaskItem] filtrées + thème actif
        WP->>WP: Convertit en SimpleTask (id, title, dueDate)
        WP-->>WV: SimpleEntry(tasks: [...])
    end

    WV-->>WV: Affiche max 3 tâches

    rect rgb(240, 255, 240)
        Note over CI,AG: Action interactive
        WV->>CI: Tap bouton ✅ → CompleteTaskIntent
        CI->>AG: ModelContainer → fetch(task.id)
        CI->>AG: task.isCompleted = true + save()
        CI->>WP: reloadAllTimelines()
        WP-->>WV: Widget mis à jour
    end
```

---

## Cycle de vie de l'application

```mermaid
flowchart TD
    A["@main SmartTaskApp"] -->|Crée| M["ModelContainer<br/>(SwiftData + App Group)"]
    A -->|Injecte| J["AppState"]
    A -->|Injecte| K["AppContainer"]
    A -->|Injecte| L["LocationManager"]

    A --> B{hasCompletedOnboarding?}
    B -->|Non| C["OnboardingView<br/>(5 étapes)"]
    B -->|Oui| D["ContentView"]
    D --> E["RootView"]
    E --> F["FloatingDock"]

    F -->|"Tab 1"| G["TaskListView<br/>+ FilterChips + ProgressHeader"]
    F -->|"Tab 2"| H["CalendarMainView<br/>Day / Week / Month / Year"]
    F -->|"Bouton +"| I["AddTaskView<br/>(Sheet modale + NLP)"]

    style A fill:#E07A5F,color:#fff
    style F fill:#81B29A,color:#fff
    style M fill:#3D405B,color:#fff
    style K fill:#457B9D,color:#fff
```

### Point d'entrée — `SmartTaskApp.swift`

| Responsabilité                | Détail                                                                                      |
| ----------------------------- | ------------------------------------------------------------------------------------------- |
| **SwiftData**                 | Crée le `ModelContainer` avec schéma `[TaskItem, UserProfile]` stocké dans l'App Group      |
| **Injection d'environnement** | Injecte `AppState`, `AppContainer`, `LocationManager`                                       |
| **Onboarding**                | Bascule entre `OnboardingView` et `ContentView` via `@AppStorage("hasCompletedOnboarding")` |
| **Thème**                     | Recrée la hiérarchie de vues quand le thème change (`.id(selectedTheme)`)                   |
| **Arguments de test**         | Supporte `--reset-onboarding` et `--skip-onboarding` pour les tests UI                      |

---

## Injection de dépendances

```mermaid
classDiagram
    class AppContainer {
        +locationManager: LocationManager
        +nlpParser: NLPParser
        +shared: AppContainer
    }

    class AppState {
        +currentContext: String
        +shared: AppState
        -defaults: UserDefaults
    }

    class TaskService {
        -widgetReloader: WidgetReloading
        +shared: TaskService
        +toggleCompletion(task, context)
        +completeTask(task, context)
        -spawnNextRecurringTask(from, interval, context)
    }

    class WidgetReloading {
        <<protocol>>
        +reloadAllTimelines()
    }
    class RealWidgetReloader {
        +reloadAllTimelines()
    }
    class MockWidgetReloader {
        +reloadAllTimelines()
    }

    class SmartTaskApp {
        +sharedModelContainer: ModelContainer
        -appState: AppState
        -appContainer: AppContainer
    }

    SmartTaskApp --> AppContainer : "injecte dans @Environment"
    SmartTaskApp --> AppState : "injecte dans @Environment"
    AppContainer --> LocationManager : "crée"
    AppContainer --> NLPParser : "crée"
    TaskService --> WidgetReloading : "utilise"
    WidgetReloading <|.. RealWidgetReloader : "Production"
    WidgetReloading <|.. MockWidgetReloader : "Tests CI"
```

---

## Arborescence du projet

```
SmartTask/
├── App/
│   ├── SmartTaskApp.swift          # Point d'entrée, ModelContainer
│   ├── AppState.swift              # État global observable
│   ├── AppContainer.swift          # DI container
│   ├── SmartTaskWidget.swift       # Widget WidgetKit
│   ├── FocusFilterIntent.swift     # Filtre Focus Mode
│   └── WidgetInfo.plist
├── Core/
│   ├── Models/
│   │   ├── TaskItem.swift          # Entité principale (SwiftData)
│   │   └── UserProfile.swift       # Profil utilisateur
│   ├── Services/
│   │   ├── NLPParser.swift         # Moteur NLP 3 couches
│   │   ├── LocationManager.swift   # Geofencing CLMonitor
│   │   ├── NotificationService.swift # Rappels et alertes
│   │   ├── TaskService.swift       # CRUD, récurrence, widget
│   │   ├── AddTaskIntent.swift     # Siri Shortcut
│   │   ├── CompleteTaskIntent.swift # Action widget interactive
│   │   ├── SmartTaskShortcuts.swift # Catalogue App Intents
│   │   └── WidgetReloader.swift    # Protocol DI pour tests
│   └── Extensions/
│       ├── Date+Calendar.swift     # Extensions Date (startOfWeek, etc.)
│       └── CategoryStyle.swift     # Couleurs par catégorie
├── DesignSystem/
│   ├── AppTheme.swift              # 4 thèmes (Terracotta, Ocean, Sunset, Forest)
│   └── DesignSystem.swift          # Couleurs, fonts, Liquid Glass, composants
├── Features/
│   ├── Calendar/
│   │   ├── CalendarMainView.swift  # Conteneur avec segment picker
│   │   └── Views/
│   │       ├── DayView.swift       # Vue jour
│   │       ├── WeekView.swift      # Vue semaine
│   │       ├── MonthView.swift     # Vue mois
│   │       └── YearView.swift      # Vue année
│   ├── Navigation/
│   │   ├── RootView.swift          # Routeur principal
│   │   └── FloatingDock.swift      # Barre de navigation flottante
│   ├── Onboarding/
│   │   ├── OnboardingView.swift    # Flow principal
│   │   ├── WelcomeView.swift       # Écran d'accueil
│   │   ├── NotificationPermissionView.swift
│   │   ├── LocationSetupView.swift
│   │   ├── LocationDefinitionView.swift
│   │   ├── LocationPickerSheet.swift
│   │   └── WidgetTutorialView.swift
│   ├── Settings/
│   │   ├── SettingsView.swift      # Paramètres généraux + thèmes
│   │   └── LocationSettingsView.swift # Gestion des lieux
│   ├── SmartInput/                 # (Logique intégrée dans AddTaskView)
│   └── TaskList/
│       ├── TaskListView.swift      # Liste principale
│       ├── AddTaskView.swift       # Création avec NLP
│       ├── TaskDetailView.swift    # Détail et édition
│       ├── CompletedTasksView.swift # Historique
│       ├── ContentView.swift       # Wrapper NavigationStack
│       └── Components/
│           ├── TaskCard.swift      # Carte de tâche
│           ├── FilterChip.swift    # Filtre par catégorie
│           ├── ProgressHeaderView.swift # Header avec progression
│           ├── HistoryPillButton.swift  # Bouton historique
│           └── ConfettiView.swift  # Animation de complétion
└── Resources/
    ├── en.lproj/Localizable.strings
    └── fr.lproj/Localizable.strings
```

---

## Stockage des données

| Donnée             | Mécanisme                    | Localisation                             |
| ------------------ | ---------------------------- | ---------------------------------------- |
| Tâches et profils  | SwiftData (SQLite)           | App Group `group.com.belhomme.SmartTask` |
| Contexte actif     | `UserDefaults`               | App Group                                |
| Thème sélectionné  | `@AppStorage`                | App Group                                |
| Lieux sauvegardés  | `UserDefaults` (JSON encodé) | Standard                                 |
| Onboarding terminé | `@AppStorage`                | Standard                                 |
