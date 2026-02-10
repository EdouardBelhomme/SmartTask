# SmartTask (Handover v1.0)

A context-aware productivity app for iOS that automatically prioritizes tasks based on your location and intent.

## 🚀 Key Features

- **Magic Switch:** Auto-filters tasks when you arrive at Work or Home (Geofencing).
- **Smart Input:** Natural Language Processing (NLP) detects dates and categories from task titles.
- **Privacy First:** All location data stays on device.
- **Widgets:** Interactive Home Screen widgets.

## 🛠️ Project Status

- **Phase:** Handover / Maintenance
- **Stability:** Release Candidate 1.0
- **Localization:** English & French (Complete)

## 📂 Documentation

- **[RUNBOOK.md](RUNBOOK.md):** Build, Test, and Release instructions.
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md):** Common issues and "Manual Mode" recovery.
- **[Architecture](_bmad-output/planning-artifacts/architecture.md):** Technical design reference.

## ⚠️ Handover Notes

- **Do not refactor** the `LocationManager` without testing background modes extensively.
- **App Groups** are hardcoded to `group.com.belhomme.SmartTask`. Do not change this without re-provisioning.
- **SwiftData** schema migration plan is required for any model changes in v1.1.

---

_Maintained by Edouard Belhomme. Prepared for Handover Feb 2026._
