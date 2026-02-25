# Design System

## Vue d'ensemble

Le design system de SmartTask repose sur un système de **thèmes dynamiques**, des **couleurs sémantiques**, la **typographie arrondie**, et l'effet **Liquid Glass** d'iOS 26.

**Fichiers sources :** `DesignSystem/AppTheme.swift`, `DesignSystem/DesignSystem.swift`

---

## Thèmes

4 thèmes disponibles, chacun définissant une palette complète :

```mermaid
graph LR
    subgraph Terracotta
        T1["Primary #E07A5F"]
        T2["Secondary #81B29A"]
        T3["Work #3D405B"]
        T4["Shopping #F2CC8F"]
    end

    subgraph Ocean
        O1["Primary #2A6CB5"]
        O2["Secondary #5BA4CF"]
        O3["Work #1D3557"]
        O4["Shopping #A8DADC"]
    end

    subgraph Sunset
        S1["Primary #E76F51"]
        S2["Secondary #E9C46A"]
        S3["Work #264653"]
        S4["Shopping #F4A261"]
    end

    subgraph Forest
        F1["Primary #2D6A4F"]
        F2["Secondary #52B788"]
        F3["Work #1B4332"]
        F4["Shopping #D8F3DC"]
    end

    style T1 fill:#E07A5F,color:#fff
    style O1 fill:#2A6CB5,color:#fff
    style S1 fill:#E76F51,color:#fff
    style F1 fill:#2D6A4F,color:#fff
```

### Couleurs par catégorie

| Catégorie    | Mapping                                     |
| ------------ | ------------------------------------------- |
| **Work**     | `AppTheme.work` — couleur sombre/neutre     |
| **Personal** | `AppTheme.personal` → alias de `primary`    |
| **Shopping** | `AppTheme.shopping` — couleur claire/accent |
| **Health**   | `AppTheme.health` → alias de `secondary`    |

### Accès aux couleurs

```swift
Color.Brand.primary    // Couleur principale du thème actif
Color.Brand.secondary  // Couleur secondaire
Color.Brand.work       // Catégorie Work
Color.Brand.shopping   // Catégorie Shopping
Color.Gradients.primary // LinearGradient topLeading→bottomTrailing
```

---

## Backgrounds adaptatifs

| Propriété         | Light Mode                         | Dark Mode           |
| ----------------- | ---------------------------------- | ------------------- |
| `lightBackground` | Teinte pastel du thème             | —                   |
| `darkBackground`  | —                                  | Noir ou noir teinté |
| `offWhite`        | `systemGroupedBackground`          | `systemGray6`       |
| `cardBackground`  | `secondarySystemGroupedBackground` | `systemGray5`       |

---

## Typographie

Police système `.rounded` pour toute l'app :

| Token             | Style                      |
| ----------------- | -------------------------- |
| `Font.App.title`  | `.title` rounded bold      |
| `Font.App.title2` | `.title2` rounded semibold |
| `Font.App.title3` | `.title3` rounded semibold |
| `Font.App.body`   | `.body` rounded            |

---

## Liquid Glass (iOS 26)

Effet natif translucide appliqué via des ViewModifiers :

### `LiquidGlass`

```swift
.liquidGlass(cornerRadius: 24, tint: .clear)
```

Applique `.glassEffect(.regular)` avec clip en `RoundedRectangle`.

### `AdaptiveCardBackground`

```swift
.cardStyle()
```

Applique `.glassEffect(.regular.interactive(true))` avec `cornerRadius: 24`.

### `.adaptiveBackground()`

Applique le background du thème actif selon le color scheme.

---

## Composants UI

### `TaskCard`

Carte principale pour afficher une tâche dans les listes.

| Élément             | Description                            |
| ------------------- | -------------------------------------- |
| Checkbox circulaire | Colorée selon la catégorie             |
| Titre               | `.headline` rounded, barré si complété |
| Due date            | Formatée, rouge si overdue             |
| Swap-to-delete      | Geste de suppression                   |

### `FilterChip`

Chip de filtre par catégorie dans le header de `TaskListView`.

| État            | Style                                         |
| --------------- | --------------------------------------------- |
| Sélectionné     | Background `category.color`, texte blanc      |
| Non-sélectionné | Background `cardBackground`, texte secondaire |

### `ProgressHeaderView`

Header avec salutation, compteur de tâches et anneau de progression.

### `HistoryPillButton`

Capsule discrète pour naviguer vers `CompletedTasksView`.

### `ConfettiView`

Animation de confettis déclenchée quand toutes les tâches sont complétées.

### `FloatingDock`

Barre de navigation flottante en bas de l'écran avec Liquid Glass.

| Bouton   | Icône               | Action        |
| -------- | ------------------- | ------------- |
| Tasks    | `checklist.checked` | Tab TaskList  |
| +        | `plus`              | Sheet AddTask |
| Calendar | `calendar`          | Tab Calendar  |

---

## `PrimaryButtonStyle`

Style de bouton principal utilisé dans l'onboarding et les formulaires :

- Background `Color.Brand.primary`
- Coins arrondis `20pt`
- Animation spring au tap
- Ombre colorée
