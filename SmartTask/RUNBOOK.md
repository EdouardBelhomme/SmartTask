# SmartTask Runbook

## 1. Project Overview

**SmartTask** is an offline-first iOS productivity app using **SwiftData**, **CoreLocation**, **WidgetKit** and **App Intents**.

- **Minimum iOS Version:** iOS 18.0+
- **Xcode Version Required:** Xcode 26.2+
- **Architecture:** MVVM, Local Storage (Privacy First)

## 2. Build Instructions

### Prerequisites

- macOS Sequoia or later
- Xcode 26.2+ installed
- Apple Developer Account (for signing)

### Building for Simulator

```bash
xcodebuild -project SmartTask/SmartTask.xcodeproj \
           -scheme SmartTask \
           -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
           -quiet build
```

### Building for Device

1. Open `SmartTask/SmartTask.xcodeproj` in Xcode.
2. Select your connected device from the run destination menu.
3. Ensure signing is configured in **Signing & Capabilities** (Select your Team) for both the App and the Widget Extension.
4. Press `Cmd + B` to build.

## 3. Testing

### Unit Tests

Run the test suite including NLP parsing logic and Geofencing managers:

```bash
xcodebuild test -project SmartTask/SmartTask.xcodeproj \
                -scheme SmartTask \
                -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

### Manual QA Checklist (Critical Flows)

1. **Onboarding:**
   - Verify permission prompts (Location, Notification).
   - "Allow" path should unlock Geofencing features.
2. **NLP Input:**
   - Type "Meeting with Client every Monday at 9am".
   - Verify: Title="Meeting with Client", Date=Next Monday 9:00, Recurrence=Weekly.
3. **Contextual Radar:**
   - Simulate location to "Work" (via Xcode Debug menu).
   - Verify the "Work" filter auto-activates.
4. **Widgets:**
   - Add "SmartTask Widget" to Home Screen.
   - Verify it reflects the current App Theme (Ocean/Terracotta).

## 4. Known Limitations

- **iPad Support:** App runs in compatibility mode (iPhone scale).
- **Sync:** None (Intentionally Local-Only for privacy).
