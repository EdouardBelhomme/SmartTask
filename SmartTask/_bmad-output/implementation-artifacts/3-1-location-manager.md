# Story 3.1: Location Manager & Permissions

Status: done

## Story

As a User,
I want to grant location permissions safely,
so that the app can detect when I arrive at specific places.

## Acceptance Criteria

1. **Given** I am in the app Settings
   **When** I enable "Location Features"
   **Then** The app requests `When In Use` authorization
2. **And** If denied, the app shows a graceful explanation

## Tasks / Subtasks

- [x] Implement LocationManager (AC: 1)
  - [x] Create/Update `Core/Services/LocationManager.swift`
  - [x] Implement `CLLocationManagerDelegate`
  - [x] Add `requestPermission()` and `authorizationStatus` tracking
- [x] UI for Permissions (AC: 1, 2)
  - [x] Update `Features/Settings/LocationSettingsView.swift`
  - [x] Add a toggle/button to request permissions
  - [x] Display an alert or text if permission is denied
- [x] Info.plist Keys (AC: 1)
  - [x] Ensure `NSLocationWhenInUseUsageDescription` is set in `Info.plist`

## Dev Agent Record

### Agent Model Used

Gemini 2.0 Flash

### Debug Log References

- Refactored `LocationManager` to inherit from `NSObject` and implement `CLLocationManagerDelegate`.
- Added reactive UI in `LocationSettingsView.swift` to handle denied permission states.
- Verified `Info.plist` contains the necessary usage descriptions.

### Completion Notes List

- Location lifecycle management is fully integrated with modern iOS 17 APIs and SwiftUI Observation.
- UX provides clear feedback when permissions are missing.

### File List

- `SmartTask/Core/Services/LocationManager.swift`
- `SmartTask/Features/Settings/LocationSettingsView.swift`
- `SmartTask/Resources/Info.plist`
