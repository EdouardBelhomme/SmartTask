# SmartTask Runbook

## 1. Prerequisites

- **macOS** Sequoia or later
- **Xcode** 26.2+
- **Target iOS**: iOS 26.0+
- **Simulator**: iPhone 17 Pro
- Apple Developer Account (for signing)

## 2. Build

### Simulator

```bash
xcodebuild -project SmartTask.xcodeproj \
           -scheme SmartTask \
           -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
           -quiet build
```

### Physical Device

1. Open `SmartTask.xcodeproj` in Xcode.
2. Select the connected device.
3. Verify signing in **Signing & Capabilities** (App + Widget Extension).
4. `Cmd + B` to build, `Cmd + R` to run.

## 3. Testing

### Unit Tests (Swift Testing)

```bash
xcodebuild test -project SmartTask.xcodeproj \
                -scheme SmartTask \
                -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

### UI Tests (XCTest)

UI tests cover: onboarding, task creation, calendar navigation.

### Manual QA Checklist

1. **NLP** — Type "Meeting with client Monday at 9am" → verify title, date, category.
2. **Subtasks** — Type a bulleted list → verify automatic detection.
3. **Recurrence** — Type "Gym every Tuesday" → verify weekly recurrence.
4. **Calendar** — Navigate between Day / Week / Month / Year views.
5. **Geofencing** — Simulate a location (Xcode > Debug > Simulate Location) → verify auto-filter.
6. **Widget** — Add widget, verify it reflects the active theme.

## 4. CI/CD

Github Actions pipeline (`.github/workflows/ios.yml`):

- Automatic build on every push
- Unit test execution
- `TaskService` uses dependency injection (`WidgetReloading` protocol) to avoid `WidgetCenter` deadlocks in CI.

## 5. Known Limitations

- **iPad**: Compatibility mode (no dedicated interface).
- **Sync**: Intentionally local-only (Privacy First).
- **Liquid Glass**: Requires iOS 26+ minimum.
