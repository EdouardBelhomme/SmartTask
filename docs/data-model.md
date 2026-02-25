# Modèle de données

## Vue d'ensemble

SmartTask utilise **SwiftData** comme couche de persistance. La base SQLite est stockée dans l'App Group (`group.com.belhomme.SmartTask`) pour être accessible par l'app et le widget.

---

## Diagramme entité-relation

```mermaid
erDiagram
    TaskItem {
        UUID id PK "Unique, auto-généré"
        String title "Titre de la tâche"
        String details "Description optionnelle"
        Date dueDate "Date d'échéance (nullable)"
        Bool isCompleted "État de complétion"
        Int priority "0=Normal, 1=Haute, 2=Urgente"
        Date createdAt "Date de création"
        String category "Personal, Work, Shopping, Health"
        Bool reminder24h "Rappel 24h avant"
        Bool reminder1h "Rappel 1h avant"
        Bool reminderAtDeadline "Rappel à l'échéance"
        String recurrenceInterval "daily, weekly, monthly, yearly (nullable)"
        Date recurrenceEnd "Fin de récurrence (nullable)"
    }

    UserProfile {
        String name "Nom de l'utilisateur"
    }

    TaskItem ||--o{ TaskItem : "subTasks (cascade delete)"
    TaskItem }o--|| TaskItem : "parentTask (inverse)"
```

---

## `TaskItem`

Entité principale représentant une tâche utilisateur.

### Propriétés

| Propriété            | Type      | Défaut       | Description                                    |
| -------------------- | --------- | ------------ | ---------------------------------------------- |
| `id`                 | `UUID`    | Auto         | Identifiant unique (`@Attribute(.unique)`)     |
| `title`              | `String`  | `""`         | Titre affiché dans la liste                    |
| `details`            | `String`  | `""`         | Notes additionnelles                           |
| `dueDate`            | `Date?`   | `nil`        | Date d'échéance                                |
| `isCompleted`        | `Bool`    | `false`      | Tâche terminée                                 |
| `priority`           | `Int`     | `0`          | Niveau de priorité                             |
| `createdAt`          | `Date`    | `Date()`     | Horodatage de création                         |
| `category`           | `String`  | `"Personal"` | Catégorie contextuelle                         |
| `reminder24h`        | `Bool`    | `false`      | Notification 24h avant                         |
| `reminder1h`         | `Bool`    | `false`      | Notification 1h avant                          |
| `reminderAtDeadline` | `Bool`    | `false`      | Notification à l'échéance                      |
| `recurrenceInterval` | `String?` | `nil`        | `"daily"`, `"weekly"`, `"monthly"`, `"yearly"` |
| `recurrenceEnd`      | `Date?`   | `nil`        | Date de fin de récurrence                      |

### Relations

| Relation     | Type         | Règle                 | Description         |
| ------------ | ------------ | --------------------- | ------------------- |
| `subTasks`   | `[TaskItem]` | Cascade delete        | Sous-tâches enfants |
| `parentTask` | `TaskItem?`  | Inverse de `subTasks` | Tâche parente       |

---

## Cycle de vie complet d'une tâche

```mermaid
sequenceDiagram
    participant U as 👤 Utilisateur
    participant ATV as AddTaskView
    participant NLP as NLPParser
    participant SD as SwiftData
    participant TS as TaskService
    participant NS as NotificationService
    participant WK as WidgetKit

    Note over U,WK: 1. CRÉATION
    U->>ATV: Saisit texte naturel
    ATV->>NLP: parse(text)
    NLP-->>ATV: ParsedTask (title, date, category, recurrence)
    U->>ATV: Valide la création
    ATV->>SD: context.insert(TaskItem)
    ATV->>NS: scheduleReminders(task)
    ATV->>WK: reloadAllTimelines()

    Note over U,WK: 2. RAPPELS
    NS-->>U: 🔔 Notification 24h avant
    NS-->>U: 🔔 Notification 1h avant
    NS-->>U: 🔔 Notification à l'échéance

    Note over U,WK: 3. COMPLÉTION
    U->>TS: Tap checkbox
    TS->>SD: task.isCompleted = true
    TS->>SD: Propage aux sous-tâches
    TS->>NS: cancelReminders(task)

    alt Tâche récurrente
        TS->>TS: calculateNextDate()
        TS->>SD: insert(nouvelle occurrence)
    end

    TS->>WK: reloadAllTimelines()

    Note over U,WK: 4. SUPPRESSION
    U->>SD: context.delete(task)
    SD->>SD: Cascade → supprime sous-tâches
```

---

## Comportement parent-enfant détaillé

```mermaid
flowchart TD
    A["Compléter une sous-tâche"] --> B{Toutes les sous-tâches complétées ?}
    B -->|Oui| C["Parent auto-complété"]
    C --> D{Parent a une récurrence ?}
    D -->|Oui| E["Créer prochaine occurrence"]
    D -->|Non| F["Fin"]
    B -->|Non| F

    G["Décompléter une sous-tâche"] --> H["Parent démarqué automatiquement"]

    I["Compléter un parent"] --> J["Toutes sous-tâches complétées"]
    K["Décompléter un parent"] --> L["Toutes sous-tâches décomplétées"]

    style C fill:#81B29A,color:#fff
    style E fill:#E07A5F,color:#fff
    style H fill:#F2CC8F,color:#000
```

---

## `UserProfile`

Entité simple pour les données utilisateur.

| Propriété | Type     | Défaut | Description                |
| --------- | -------- | ------ | -------------------------- |
| `name`    | `String` | `""`   | Nom affiché dans le header |

---

## `TaskService` — Logique métier

```mermaid
flowchart TD
    subgraph toggleCompletion["toggleCompletion(task, context)"]
        A["Bascule isCompleted"] --> B{Complété ?}
        B -->|Oui| C["Désactive rappels"]
        C --> D["Complète sous-tâches"]
        D --> E{Parent existe ?}
        E -->|Oui| F{Toutes sous-tâches OK ?}
        F -->|Oui| G["Complète parent"]
        G --> H{Parent récurrent ?}
        H -->|Oui| I["spawn next"]
        E -->|Non| J{Tâche récurrente ?}
        J -->|Oui| I
        B -->|Non| K["Décomplète sous-tâches"]
        K --> L{Parent complété ?}
        L -->|Oui| M["Décomplète parent"]
    end

    I --> N["context.save()"]
    F -->|Non| N
    J -->|Non| N
    H -->|Non| N
    L -->|Non| N
    M --> N
    N --> O["reloadAllTimelines()"]
```

### Récurrence — `spawnNextRecurringTask`

Quand une tâche récurrente est complétée, `TaskService` crée automatiquement une nouvelle tâche identique à la date suivante :

| Intervalle | Calcul              |
| ---------- | ------------------- |
| `daily`    | `dueDate + 1 jour`  |
| `weekly`   | `dueDate + 7 jours` |
| `monthly`  | `dueDate + 1 mois`  |
| `yearly`   | `dueDate + 1 an`    |

La récurrence s'arrête automatiquement si `recurrenceEnd` est dépassée.

---

## Initialisation du ModelContainer

```mermaid
flowchart TD
    A["SmartTaskApp.init"] --> B["Schema([TaskItem, UserProfile])"]
    B --> C["containerURL(App Group)"]
    C --> D{Dossier existe ?}
    D -->|Non| E["createDirectory()"]
    D -->|Oui| F["storeURL = group/SmartTask.sqlite"]
    E --> F
    F --> G["ModelConfiguration(url: storeURL)"]
    G --> H["ModelContainer(for: schema)"]
    H --> I["Injecté via .modelContainer()"]

    style A fill:#E07A5F,color:#fff
    style H fill:#3D405B,color:#fff
```
