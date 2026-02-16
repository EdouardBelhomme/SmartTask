# Developer Guide 🛠️

This guide is for developers who want to build, test, and contribute to SmartTask.

## Prerequisites

- **Xcode 26.2+** (Required for Swift 6 features & iPhone 17 Pro Sim)
- **iOS 26.0+** SDK
- **Git**

## Build Instructions

1.  **Clone the Repository:**
    ```bash
    git clone https://github.com/EdouardBelhomme/SmartTask.git
    cd SmartTask
    ```
2.  **Open in Xcode:**
    Double-click `SmartTask.xcodeproj`.
3.  **Check Scheme:**
    Ensure the `SmartTask` scheme is selected (Top left next to the Stop button).
4.  **Run:** `Cmd+R`.

> **Note:** If you see build errors related to signing, select your personal Team in **Project Settings > Signing & Capabilities**.

## Coding Standards (C-F8)

We follow the strictly enforced **C-F8 Standard** (Epitech Style):

1.  **NO comments inside code:** Functions must be self-explanatory.
2.  **Header Documentation Allowed:** Use `///` above functions/classes to document them.
3.  **Clean Code:** Variable names must be descriptive (e.g., `userProfile` instead of `usr`).
4.  **SwiftLint:** Verify compliance before pushing.

## CI/CD Workflow

We use **GitHub Actions** (`.github/workflows/ios.yml`) to automatically:

1.  Build the project.
2.  Run Unit Tests.
3.  Run UI Tests.

> **Important:** The CI runs on `macos-latest` (virtual machine). Some UI tests involving complex animations might be flaky and are handled with retries.
