# Story 1.6: Onboarding Flow

Status: review

<!-- Note: Validation is optional. Run validate-create-story for quality check before dev-story. -->

## Story

As a User,
I want to be guided through a welcoming onboarding experience that sets up my profile, locations, and system permissions,
so that I can immediately get value from the app's contextual features and understand how to use it.

## Acceptance Criteria

1.  **Welcome Screen:**
    *   **Given** the user launches the app for the first time (determined by `@AppStorage("hasCompletedOnboarding")`),
    *   **Then** show a "Welcome" view with the "Liquid Glass" aesthetic.
    *   **And** allow the user to enter their name.
    *   **And** persist the name to `UserProfile`.

2.  **Location & Context Setup:**
    *   **Given** the user proceeds to the "Setup" step,
    *   **Then** explain the value of "Contextual" features (Work vs Home).
    *   **When** the user taps "Enable Location",
    *   **Then** request `locationManager.requestAlwaysAuthorization()` (or `WhenInUse` initially, then upgrade if needed, but per requirements: request appropriate permissions for background geofencing).
    *   **And** allow setting a basic "Home" and "Work" location (optional at this stage, or placeholder).

3.  **Widget Tutorial:**
    *   **Given** the user proceeds to the "Tips" step,
    *   **Then** show a tutorial (static image or GIF) on how to add the SmartTask widget.
    *   **And** explain that the widget keeps their context on the Home Screen.

4.  **Completion State:**
    *   **When** the user completes the flow,
    *   **Then** set `@AppStorage("hasCompletedOnboarding") = true`.
    *   **And** transition to the main `TaskListView`.

5.  **Design System Compliance:**
    *   **Then** all screens must strictly follow the "Liquid Glass" aesthetic (blur materials, rounded corners, soft shadows) as defined in UX.

## Tasks / Subtasks

- [x] Implement Onboarding State Management (AC: 1, 4)
  - [x] Add `@AppStorage("hasCompletedOnboarding")` to `SmartTaskApp.swift`.
  - [x] Create a conditional switch in `SmartTaskApp` body to show `OnboardingView` or `ContentView`.
- [x] Create Onboarding View Structure (AC: 1, 5)
  - [x] Create `Features/Onboarding/OnboardingView.swift`.
  - [x] Implement a `TabView` with `PageTabViewStyle` for the slides.
  - [x] Apply "Liquid Glass" background (mesh gradient or blur).
- [x] Implement Welcome Step (AC: 1)
  - [x] Create `WelcomeView.swift`.
  - [x] Add TextField for User Name.
  - [x] Save name to `UserProfile` (create if missing in `Core/Models`).
- [x] Implement Location Permission Step (AC: 2)
  - [x] Create `LocationSetupView.swift`.
  - [x] Add "Enable Location" button that calls `LocationManager.requestPermission()`.
  - [x] *Correction:* Ensure `LocationManager` is updated to request `Always` if that's the strategic goal, or stick to `WhenInUse` and explain background limitations.
- [x] Implement Widget Tutorial Step (AC: 3)
  - [x] Create `WidgetTutorialView.swift`.
  - [x] Add instructional assets/text.
  - [x] Add "Get Started" button to finish onboarding.

## Dev Notes

### Architecture & Pattern
- **State:** Use `AppStorage` for the simple boolean flag. Use `EnvironmentObject` for accessing `LocationManager`.
- **Navigation:** This is a modal flow or a root view switch. Root view switch is preferred for a "First Run" experience to avoid navigation stack complexity.
- **Permissions:** The `LocationManager` update to support `Always` auth was discussed in the "Party Mode" and should be implemented if not already present.

### Project Structure
- Place all new views in `Features/Onboarding/`.
- Ensure `UserProfile` model exists in `Core/Models/` or create a simple wrapper for UserDefaults if a full SwiftData model isn't needed yet for just the name.

### References
- [UX Design Specification] for "Liquid Glass" visual details.
- [Architecture] for `LocationManager` usage.

## Dev Agent Record

### Agent Model Used
BMad Master (Create Story)

### Debug Log References
- N/A

### Completion Notes List
- Generated 1-6-onboarding-flow.md based on explicit user request.
- Added tasks for State Management, UI implementation, and Permission logic.

### File List
- _bmad-output/implementation-artifacts/1-6-onboarding-flow.md
- SmartTask/Core/Models/UserProfile.swift
- SmartTask/Features/Onboarding/OnboardingView.swift
- SmartTask/Features/Onboarding/WelcomeView.swift
- SmartTask/Features/Onboarding/LocationSetupView.swift
- SmartTask/Features/Onboarding/WidgetTutorialView.swift
- SmartTaskUITests/OnboardingUITests.swift
