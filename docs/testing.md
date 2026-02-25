# Testing

## Vue d'ensemble

SmartTask utilise **Swift Testing** pour les tests unitaires et **XCTest** pour les tests UI. Les tests sont exécutés automatiquement via **GitHub Actions** à chaque push.

---

## Structure des tests

```mermaid
flowchart LR
    subgraph Unit["Tests Unitaires (Swift Testing)"]
        A["TaskItemTests"]
        B["TaskServiceTests"]
        C["NLPParserTests"]
        D["NotificationServiceTests"]
        E["LocationManagerTests"]
        F["DateExtensionTests"]
        G["SmartTaskTests"]
    end

    subgraph UI["Tests UI (XCTest)"]
        H["OnboardingUITests"]
        I["TaskCreationUITests"]
        J["CalendarNavigationUITests"]
        K["SmartTaskUITests"]
        L["SmartTaskUITestsLaunchTests"]
    end

    style Unit fill:#81B29A,color:#fff
    style UI fill:#E07A5F,color:#fff
```

---

## Tests unitaires

### `TaskItemTests`

Validation du modèle `TaskItem` : initialisation, valeurs par défaut, relations parent-enfant.

### `TaskServiceTests`

Tests de `TaskService` : toggle completion, propagation parent ↔ enfant, récurrence, spawn de tâches. Utilise `MockWidgetReloader` pour éviter les deadlocks `WidgetCenter`.

### `NLPParserTests`

Tests du moteur NLP : détection de dates, catégories (keywords + embeddings), récurrence, sous-tâches, multi-tâches.

### `NotificationServiceTests`

Tests de `NotificationService` : scheduling, annulation, permissions.

### `LocationManagerTests`

Tests de `LocationManager` : sauvegarde/suppression de lieux, chargement.

### `DateExtensionTests`

Tests des extensions `Date+Calendar` : `startOfWeek`, `daysInWeek`, `daysInMonth`, `isSameDay`, `isToday`.

---

## Tests UI

### `OnboardingUITests`

Parcours complet de l'onboarding : Welcome → Notifications → Location → Widget → App.

### `TaskCreationUITests`

Création de tâche via Smart Input : saisie de texte, vérification du parsing NLP.

### `CalendarNavigationUITests`

Navigation entre les 4 vues du calendrier : segment picker, navigation ← →.

---

## Arguments de lancement

| Argument             | Effet                     | Utilisé par                                        |
| -------------------- | ------------------------- | -------------------------------------------------- |
| `--reset-onboarding` | Réinitialise l'onboarding | `OnboardingUITests`                                |
| `--skip-onboarding`  | Skip l'onboarding         | `TaskCreationUITests`, `CalendarNavigationUITests` |

---

## CI/CD — GitHub Actions

**Fichier :** `.github/workflows/ios.yml`

```mermaid
flowchart LR
    A["Push / PR"] --> B["GitHub Actions"]
    B --> C["xcodebuild build"]
    C --> D["xcodebuild test"]
    D --> E{Tests OK ?}
    E -->|Oui| F["✅ Build Success"]
    E -->|Non| G["❌ Build Failed"]
```

### Configuration

| Paramètre     | Valeur         |
| ------------- | -------------- |
| **Runner**    | macOS (latest) |
| **Xcode**     | 26.2+          |
| **Simulator** | iPhone 17 Pro  |
| **Scheme**    | SmartTask      |

### Protection CI — `WidgetReloading`

Le `TaskService` utilise l'injection de dépendances (`WidgetReloading` protocol) pour remplacer `WidgetCenter.shared.reloadAllTimelines()` par un `MockWidgetReloader` pendant les tests. Sans ça, l'appel à `WidgetCenter` dans l'environnement CI provoque un **deadlock** et un timeout.

---

## Commandes

```bash
# Build
xcodebuild -project SmartTask.xcodeproj \
           -scheme SmartTask \
           -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
           -quiet build

# Tests unitaires + UI
xcodebuild test -project SmartTask.xcodeproj \
                -scheme SmartTask \
                -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```
