# Widgets & App Intents

## Vue d'ensemble

SmartTask propose un **widget Home Screen** via WidgetKit qui affiche les 3 prochaines tâches non-complétées avec une action interactive de complétion.

**Fichier source :** `App/SmartTaskWidget.swift` (193 lignes)

---

## Architecture du Widget

```mermaid
flowchart TD
    A["SmartTaskWidget"] --> B["Provider (TimelineProvider)"]
    B --> C["fetchTasks()"]
    C --> D["ModelContainer via App Group"]
    D --> E["Fetch TaskItem non-complétées"]
    E --> F["Filtre par contexte actif"]
    F --> G["Convertit en SimpleTask"]
    G --> H["SimpleEntry (Timeline)"]
    H --> I["SmartTaskWidgetEntryView"]

    I --> J["Bouton CompleteTaskIntent"]
    J --> K["Complète la tâche"]
    K --> L["reloadAllTimelines()"]

    style A fill:#E07A5F,color:#fff
    style J fill:#81B29A,color:#fff
```

---

## Timeline Provider

| Méthode            | Rôle                                      |
| ------------------ | ----------------------------------------- |
| `placeholder(in:)` | Entrée vide pour le preview               |
| `getSnapshot(in:)` | Entrée vide pour la galerie de widgets    |
| `getTimeline(in:)` | Fetch les tâches réelles, policy `.atEnd` |

### `fetchTasks()`

1. Ouvre le `ModelContainer` via l'App Group (`group.com.belhomme.SmartTask`)
2. Fetch toutes les `TaskItem` non-complétées, triées par `dueDate` puis `createdAt`
3. Filtre par le contexte actif lu depuis `UserDefaults`
4. Exclut les sous-tâches (`parentTask == nil`)
5. Convertit en `SimpleTask` (struct légère avec `id`, `title`, `dueDate`)

---

## Vue du Widget

| Élément        | Description                                                    |
| -------------- | -------------------------------------------------------------- |
| **Header**     | Logo sparkle + "SmartTask" coloré selon le thème actif         |
| **Liste**      | Max 3 tâches avec titre, heure, et bouton de complétion        |
| **État vide**  | Message localisé "widget_empty_state"                          |
| **Background** | Gradient adaptif (thème + dark mode) via `containerBackground` |
| **Familles**   | `.systemSmall`, `.systemMedium`                                |

---

## App Intents

### `CompleteTaskIntent`

Action interactive depuis le widget qui complète une tâche.

| Propriété | Type            | Description                         |
| --------- | --------------- | ----------------------------------- |
| `taskId`  | `String` (UUID) | Identifiant de la tâche à compléter |

**Flow :**

1. Ouvre le `ModelContainer` via App Group
2. Cherche la tâche par UUID
3. Marque comme complétée + complète toutes les sous-tâches
4. Sauvegarde le contexte et recharge les timelines

### `AddTaskIntent`

Raccourci Siri pour créer une tâche.

| Propriété  | Type      | Description                                  |
| ---------- | --------- | -------------------------------------------- |
| `title`    | `String?` | Titre de la tâche (défaut: "Nouvelle tâche") |
| `category` | `String?` | Catégorie (défaut: "Personal")               |

**Comportement :** Ouvre l'app (`openAppWhenRun = true`), insère la tâche dans le `ModelContext`.

### `SmartTaskShortcuts`

Catalogue de raccourcis exposé au système pour Siri et Spotlight.

---

## Partage de données App ↔ Widget

```mermaid
flowchart LR
    A["App principale"] -->|Écriture| B["App Group SQLite"]
    C["Widget"] -->|Lecture| B
    A -->|Écriture| D["UserDefaults App Group"]
    C -->|Lecture| D

    D -->|Contexte actif| E["currentContext"]
    D -->|Thème| F["selectedTheme"]

    style B fill:#3D405B,color:#fff
    style D fill:#81B29A,color:#fff
```
