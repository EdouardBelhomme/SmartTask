# Onboarding

## Vue d'ensemble

L'onboarding guide le nouvel utilisateur à travers la configuration initiale en **5 étapes**. Il est affiché une seule fois (flag `hasCompletedOnboarding` dans `UserDefaults`).

---

## Flow

```mermaid
flowchart TD
    A["OnboardingView"] --> B["WelcomeView"]
    B -->|Continuer| C["NotificationPermissionView"]
    C -->|Autoriser / Skip| D["LocationSetupView"]
    D -->|Activer| E["LocationDefinitionView"]
    E -->|Sauvegarder| F["WidgetTutorialView"]
    D -->|Skip| F
    F -->|Terminer| G["hasCompletedOnboarding = true"]
    G --> H["ContentView (app principale)"]

    style A fill:#E07A5F,color:#fff
    style H fill:#81B29A,color:#fff
```

---

## Écrans

### 1. `WelcomeView`

Écran d'accueil avec logo, nom de l'app et présentation des fonctionnalités principales.

### 2. `NotificationPermissionView`

Demande l'autorisation pour les notifications locales via `NotificationService.requestPermission()`. L'utilisateur peut passer cette étape.

### 3. `LocationSetupView`

Demande l'autorisation de localisation (`Always`) via `LocationManager.requestPermission()`. Explique pourquoi le monitoring en arrière-plan est nécessaire.

### 4. `LocationDefinitionView`

Permet de définir les lieux "Home" et "Work" sur une carte interactive :

- Utilise `LocationPickerSheet` avec une `Map` MapKit
- L'utilisateur place un pin et définit le rayon de la zone
- Sauvegarde via `LocationManager.saveLocation()`

### 5. `WidgetTutorialView`

Guide visuel pour ajouter le widget SmartTask sur l'écran d'accueil.

---

## Flags de test

| Argument             | Effet                                    |
| -------------------- | ---------------------------------------- |
| `--reset-onboarding` | Remet `hasCompletedOnboarding` à `false` |
| `--skip-onboarding`  | Met `hasCompletedOnboarding` à `true`    |

Utilisés dans les tests UI pour contrôler le point d'entrée.
