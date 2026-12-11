# SmartTask 🧠 ✨

**SmartTask** is an intelligent, privacy-first iOS productivity assistant that adapts to your context. Unlike traditional to-do lists, SmartTask uses **Natural Language Processing (NLP)** and **Geofencing** to show you the right task at the right time and place.

## 🚀 Key Features

- **🗣️ Smart Input:** Type naturally (e.g., _"Meeting with Client X next Monday at 9am"_), and SmartTask extracts the title, date, recurrence, and category automatically. Under the hood, a hybrid engine combines `NSDataDetector` (dates and times), `NLTagger` (language detection and part-of-speech tagging) and multilingual keyword lists (EN, FR, ES, DE); when no keyword matches, it falls back to Apple's pre-trained word embeddings (`NLEmbedding`) to pick the closest category by semantic distance. No custom model is trained: it relies only on Apple's built-in models, running entirely on the device.
- **📍 Context-Aware:** Define locations (Home, Work). The app automatically filters your list based on where you are.
- **🎨 Adaptive Themes:** Beautiful, harmonious themes (Terracotta, Ocean, Forest) that adapt across the app and widgets.
- **🔒 Privacy First:** Your data never leaves your device. Built with SwiftData and CloudKit (optional sync), ensuring total privacy.
- **🧩 Interactive Widgets:** View and complete tasks directly from your Home Screen without opening the app.

## 🛠️ Quick Start

### Prerequisites

- Xcode 26.2+ (Required)
- iOS 26.0+ (Target: iPhone 17 Pro)

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/EdouardBelhomme/SmartTask.git
    cd SmartTask
    ```
2.  **Open in Xcode:**
    Double-click `SmartTask.xcodeproj`.
3.  **Run:**
    Select your simulator (e.g., iPhone 17 Pro) and press `Cmd+R`.

> **Note:** For Geofencing features to work in the Simulator, use `Features > Location > Custom Location` to simulate moving between zones.

## 📚 Documentation

- [**User Guide**](docs/USER_GUIDE.md): How to use the app effectively.
- [**Developer Guide**](docs/DEVELOPER_GUIDE.md): Build, test, and contribution standards.
- [**Architecture**](docs/ARCHITECTURE.md): Technical deep-dive (MVVM, SwiftData).
- [**API Reference**](docs/API_REFERENCE.md): Detailed model and manager documentation.
- [**Design System**](docs/DESIGN_SYSTEM.md): Themes and UI components.

## 👨‍💻 Author

**Edouard Belhomme** - Lead Developer & Product Owner.
_Student Project @ Epitech Digital._
