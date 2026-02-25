# Onboarding

## Overview

The onboarding guides new users through the initial setup in **5 steps**. It is displayed only once (flag `hasCompletedOnboarding` in `UserDefaults`).

---

## Flow

```mermaid
flowchart TD
    A["OnboardingView"] --> B["WelcomeView"]
    B -->|Continue| C["NotificationPermissionView"]
    C -->|Allow / Skip| D["LocationSetupView"]
    D -->|Enable| E["LocationDefinitionView"]
    E -->|Save| F["WidgetTutorialView"]
    D -->|Skip| F
    F -->|Finish| G["hasCompletedOnboarding = true"]
    G --> H["ContentView (main app)"]

    style A fill:#E07A5F,color:#fff
    style H fill:#81B29A,color:#fff
```

---

## Screens

### 1. `WelcomeView`

Welcome screen with logo, app name, and presentation of the core features.

### 2. `NotificationPermissionView`

Requests local notification authorization via `NotificationService.requestPermission()`. The user can skip this step.

### 3. `LocationSetupView`

Requests location authorization (`Always`) via `LocationManager.requestPermission()`. Explains why background monitoring is needed.

### 4. `LocationDefinitionView`

Allows defining "Home" and "Work" locations on an interactive map:

- Uses `LocationPickerSheet` with a MapKit `Map`
- User places a pin and defines the zone radius
- Saves via `LocationManager.saveLocation()`

### 5. `WidgetTutorialView`

Visual guide for adding the SmartTask widget to the Home Screen.

---

## Test Flags

| Argument             | Effect                                     |
| -------------------- | ------------------------------------------ |
| `--reset-onboarding` | Resets `hasCompletedOnboarding` to `false` |
| `--skip-onboarding`  | Sets `hasCompletedOnboarding` to `true`    |

Used in UI tests to control the entry point.
