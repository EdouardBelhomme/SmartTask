# Calendrier

## Vue d'ensemble

Le calendrier intégré offre **4 vues** (Jour, Semaine, Mois, Année) accessibles via un segment picker dans `CalendarMainView`. Chaque vue affiche les tâches pertinentes à sa plage temporelle, groupées par jour, avec les tâches en retard en bas.

---

## Hiérarchie des vues

```mermaid
flowchart TD
    A["CalendarMainView<br/>(Segment Picker)"] -->|"Jour"| B["DayView"]
    A -->|"Semaine"| C["WeekView"]
    A -->|"Mois"| D["MonthView"]
    A -->|"Année"| E["YearView"]

    B --> F["Navigation ← →<br/>Liste tâches du jour"]
    C --> G["Grille 7 jours<br/>+ weekTasksView"]
    D --> H["Grille mois avec dots<br/>+ monthTasksView"]
    E --> I["12 mini-mois<br/>+ yearTasksView"]

    G --> J["daySectionView(date, tasks)"]
    H --> J
    I --> K["monthSectionView(month, days)"]
    K --> J

    J --> L["TaskCard + NavigationLink<br/>→ TaskDetailView"]

    style A fill:#E07A5F,color:#fff
    style J fill:#81B29A,color:#fff
    style L fill:#3D405B,color:#fff
```

---

## Flux de rendu d'une vue calendrier

```mermaid
sequenceDiagram
    participant U as 👤 Utilisateur
    participant CVM as CalendarMainView
    participant WV as WeekView
    participant SD as SwiftData
    participant TC as TaskCard
    participant TS as TaskService

    U->>CVM: Sélectionne "Semaine"
    CVM->>WV: Affiche WeekView(currentWeek)

    rect rgb(240, 248, 255)
        Note over WV,SD: Chargement des tâches
        WV->>WV: currentWeek.daysInWeek() → [7 dates]
        loop Pour chaque jour
            WV->>SD: @Query tasks
            WV->>WV: tasksForDate(day) → filtre par isSameDay + !isCompleted
        end
    end

    rect rgb(255, 245, 238)
        Note over WV,WV: Organisation des sections
        WV->>WV: Sépare futureDays et pastDays
        WV->>WV: futureDays.forEach → daySectionView
        WV->>WV: pastDays.forEach → section "EN RETARD" rouge
    end

    WV-->>U: Affiche les sections groupées par jour
    U->>TC: Tap checkbox sur une tâche
    TC->>TS: toggleCompletion(task, modelContext)
    TS-->>WV: @Query se rafraîchit automatiquement
```

---

## Logique de filtrage détaillée

```mermaid
flowchart TD
    A["@Query var tasks: [TaskItem]"] --> B["tasksForDate(date)"]
    B --> C{dueDate != nil ?}
    C -->|Non| D["❌ Exclue"]
    C -->|Oui| E{isCompleted ?}
    E -->|Oui| D
    E -->|Non| F{dueDate.isSameDay(date) ?}
    F -->|Non| D
    F -->|Oui| G["✅ Incluse"]

    G --> H["Tri par heure (dueDate)"]
    H --> I{dueDate < now et pas aujourd'hui ?}
    I -->|Oui| J["📍 Classée en bas (overdue)"]
    I -->|Non| K["📍 Classée en haut (actuel/futur)"]

    style G fill:#81B29A,color:#fff
    style J fill:#E07A5F,color:#fff
    style K fill:#457B9D,color:#fff
```

---

## Vues détaillées

### DayView

```mermaid
flowchart LR
    subgraph DayView["DayView"]
        Nav["← Prev | Date | Next →"]
        Header["Header : Aujourd'hui / date formatée"]
        List["Liste des tâches du jour<br/>(triées, overdue en bas)"]
        Empty["État vide si aucune tâche"]
    end

    Nav --> Header --> List
    List -->|"Si vide"| Empty
```

| Élément        | Description                                     |
| -------------- | ----------------------------------------------- |
| **Navigation** | Flèches ← → pour changer de jour                |
| **Header**     | "Aujourd'hui" ou jour complet formaté           |
| **Liste**      | Tâches du jour triées, overdue en bas           |
| **Filtrage**   | `tasksForDate()` : `isSameDay` + `!isCompleted` |

### WeekView

```mermaid
flowchart TD
    subgraph WeekView["WeekView"]
        Nav["← Prev | Semaine | Next →"]
        Grid["Grille 7 jours (sélectables)"]
        Future["📗 Sections jours futurs + aujourd'hui"]
        Past["📕 Section EN RETARD (jours passés)"]
        Empty["État vide"]
    end

    Nav --> Grid
    Grid --> Future
    Grid --> Past
    Future -->|"Si tout vide"| Empty
```

### MonthView

```mermaid
flowchart TD
    subgraph MonthView["MonthView"]
        Nav["← Prev | Mois Année | Next →"]
        WeekHeader["L M M J V S D"]
        Grid["Grille du mois<br/>(dots colorés par catégorie)"]
        Future["📗 Sections jours futurs"]
        Past["📕 Section EN RETARD"]
    end

    Nav --> WeekHeader --> Grid
    Grid --> Future
    Grid --> Past
```

### YearView

```mermaid
flowchart TD
    subgraph YearView["YearView"]
        Nav["← Prev | 2026 | Next →"]
        MiniMonths["12 mini-mois (3×4 grid)<br/>dots par jour"]
        FutureMonths["📗 Sections mois futurs<br/>(chaque mois → daySectionView par jour)"]
        PastMonths["📕 Section mois passés"]
    end

    Nav --> MiniMonths
    MiniMonths --> FutureMonths
    MiniMonths --> PastMonths
```

---

## Composants partagés

### `daySectionView(date:tasks:)`

Composant réutilisable (WeekView, MonthView, YearView) :

| Élément     | Description                                          |
| ----------- | ---------------------------------------------------- |
| **Header**  | Nom du jour — rouge si passé, gris si futur          |
| **Contenu** | `ForEach(tasks)` → `TaskCard` avec `NavigationLink`  |
| **Action**  | Toggle complétion via `TaskService.toggleCompletion` |
| **Rappels** | Cancel/schedule via `NotificationService`            |

### Indicateurs visuels (dots)

Dans les grilles Month et Year, chaque jour affiche des points colorés correspondant aux catégories des tâches non-complétées de ce jour.

---

## Extensions Date utilisées

| Extension        | Rôle                            |
| ---------------- | ------------------------------- |
| `startOfDay`     | Début du jour pour comparaisons |
| `startOfWeek`    | Premier jour de la semaine      |
| `startOfMonth`   | Premier jour du mois            |
| `daysInWeek()`   | Array des 7 jours de la semaine |
| `daysInMonth()`  | Array de tous les jours du mois |
| `isSameDay(as:)` | Comparaison jour calendrier     |
| `isToday`        | Raccourci pour le jour actuel   |
