# SmartTask

A context-aware productivity app for iOS — the right task, at the right place, at the right time.

## 🚀 Features

- **Smart Input (NLP)** — Natural language task creation: dates, categories, recurrence and subtasks detected automatically via a hybrid engine (RegEx + Keywords + Word Embeddings).
- **Contextual Radar (Geofencing)** — Automatically filters tasks based on your location: at the office → work tasks, at the store → shopping list.
- **Integrated Calendar** — 4 views (Day, Week, Month, Year) with fluid navigation and visual indicators.
- **Interactive Widgets** — Complete tasks from the Home Screen via WidgetKit + AppIntents.
- **iOS 26 Liquid Glass** — Translucent interface using the native `.glassEffect()` API on cards, dock and calendar.
- **Privacy First** — All data stays on device (local SwiftData, zero servers).
- **Themes** — Harmonious color palettes (Terracotta, Ocean, Forest).
- **Localization** — French and English.

## 🛠️ Tech Stack

| Component   | Technology                         |
| ----------- | ---------------------------------- |
| Language    | Swift                              |
| UI          | SwiftUI (iOS 26+)                  |
| Persistence | SwiftData (local only)             |
| NLP         | NaturalLanguage + RegEx            |
| Geolocation | CoreLocation                       |
| Widgets     | WidgetKit + AppIntents             |
| CI/CD       | Github Actions                     |
| Tests       | Swift Testing (unit) + XCTest (UI) |

## 📂 Documentation

- **[RUNBOOK.md](RUNBOOK.md)** — Build, Test and Release instructions.
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** — Common issues and solutions.
- **[projetHUB.md](projetHUB.md)** — HUB project specification (French).

### Architecture & Data

- **[Architecture](../docs/architecture.md)** — MVVM, DI, app lifecycle, module hierarchy.
- **[Data Model](../docs/data-model.md)** — TaskItem, UserProfile, SwiftData schema.
- **[Design System](../docs/design-system.md)** — Themes, colors, Liquid Glass, components.
- **[Testing](../docs/testing.md)** — Unit/UI tests, CI/CD pipeline.

### Features

- **[Smart Input (NLP)](../docs/features/smart-input.md)** — 3-layer NLP engine.
- **[Geofencing](../docs/features/geofencing.md)** — Contextual radar, background monitoring.
- **[Calendar](../docs/features/calendar.md)** — Day/Week/Month/Year views.
- **[Widgets](../docs/features/widgets.md)** — WidgetKit, App Intents.
- **[Notifications](../docs/features/notifications.md)** — Reminders, context alerts.
- **[Onboarding](../docs/features/onboarding.md)** — 5-step setup flow.
- **[Settings](../docs/features/settings.md)** — Themes, location management.

## ⚡ Quick Start

```bash
# Build for simulator
xcodebuild -project SmartTask.xcodeproj \
           -scheme SmartTask \
           -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
           build

# Run tests
xcodebuild test -project SmartTask.xcodeproj \
                -scheme SmartTask \
                -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## ⚠️ Important Notes

- **Fixed Bundle IDs**: `com.belhomme.SmartTask` (App), `com.belhomme.SmartTask.widget` (Widget), `group.com.belhomme.SmartTask` (App Group). Do not modify.
- **iOS 26+ required** for Liquid Glass (`.glassEffect()`).
- Any SwiftData schema change requires a migration plan.

---

_Developed by Edouard Belhomme — Epitech HUB Project 2026._
