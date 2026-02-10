# SmartTask Runbook

## 1. Project Overview

**SmartTask** is an iOS productivity app using **SwiftData**, **CoreLocation**, and **App Intents**.

- **Minimum iOS Version:** iOS 17.0+
- **Xcode Version Required:** Xcode 15.0+ (Swift 5.9+)

## 2. Build Instructions

### Prerequisites

- macOS Sonoma or later
- Xcode 15+ installed
- Apple Developer Account (for signing)

### Building for Simulator

```bash
xcodebuild -project SmartTask.xcodeproj \
           -scheme SmartTask \
           -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
           -quiet build
```

### Building for Device

1. Open `SmartTask.xcodeproj` in Xcode.
2. Select your connected device from the run destination menu.
3. Ensure signing is configured in **Signing & Capabilities** (Select your Team).
4. Press `Cmd + B` to build.

## 3. Testing

### Unit Tests

Currently, the project contains placeholders. To run them:

```bash
xcodebuild test -project SmartTask.xcodeproj \
                -scheme SmartTask \
                -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

### Manual QA Checklist (Critical Flows)

1. **Onboarding:**
   - Verify permission prompts (Location, Notification).
   - Verify "Don't Allow" location path (Should skip to Notifications).
   - Verify "Allow" location path (Should show Map Setup).
2. **Task Creation:**
   - Natural Language Inputs: "Buy milk tomorrow at 10am" -> Auto-sets date/time.
   - Context Updates: Tapping "Work" converts category to Work.
3. **Magic Switch (Geofencing):**
   - Simulate location change in Simulator: _Features > Location > Custom Location_.
   - Verify list filters update automatically.

## 4. Release Process

### Archiving

1. Select "Any iOS Device (arm64)" as destination.
2. Menu: **Product > Archive**.
3. Once archived, use **Type: iOS App Store** for distribution.

### App Store Metadata

- **Bundle ID:** `com.belhomme.SmartTask`
- **Version:** 1.0.0
- **Build:** Increment for each upload.

## 5. Known Limitations (Handover Context)

- **CloudKit:** Sync is enabled but requires "Background Modes > Remote Notifications" and an active iCloud account.
- **iPad Support:** App runs in compatibility mode (iPhone scale) on iPad.
- **Localization:** Full support for English (`en`) and French (`fr`). Strings are in `Localizable.strings`.
