---
stepsCompleted: [1, 2, 3, 4]
inputDocuments: ['_bmad-output/project-context.md', 'docs/PRD.md', 'projetHUB.md', '_bmad-output/planning-artifacts/ux-design-specification.md', '_bmad-output/planning-artifacts/architecture.md']
workflowType: 'epics'
status: 'complete'
---

# SmartTask - Epic Breakdown

## Overview

This document provides the complete epic and story breakdown for SmartTask, decomposing the requirements from the PRD, UX Design, and Architecture into implementable stories.

## Requirements Inventory

### Functional Requirements

FR1: Smart Input (NLP) - "En tant qu'utilisateur, je veux saisir une phrase comme 'Envoyer le rapport à Michel vendredi à 14h' pour que l'application crée automatiquement la tâche avec la bonne date et le bon titre." (Priority: High)
FR2: Geofencing (Contexte Spatial) - "En tant qu'utilisateur, je veux que l'application détecte quand j'arrive au bureau pour m'afficher automatiquement ma liste 'Travail'." (Priority: High)
FR3: Focus Filters (Contexte Système) - "En tant qu'utilisateur, je veux que ma liste se filtre automatiquement lorsque j'active le mode 'Ne pas déranger' ou 'Travail' sur mon iPhone." (Priority: Medium)
FR4: Notifications Contextuelles - "En tant qu'utilisateur, je veux être notifié d'une tâche uniquement lorsque je suis dans le bon contexte (Lieu/Temps) pour la réaliser." (Priority: Medium)
FR5: Widgets Adaptatifs - "En tant qu'utilisateur, je veux voir mes tâches pertinentes directement sur l'écran d'accueil." (Priority: Low)
FR6: CRUD Tâches - Create, Read, Update, Delete tasks with metadata (Implied from Phase 2).
FR7: Sync iCloud - Seamless synchronization across devices (Implied from Phase 2).

### NonFunctional Requirements

NFR1: Privacy First - Tout le traitement (NLP, Location) doit se faire en local (On-Device).
NFR2: Platform - iOS 17+ (SwiftUI, Swift 6).
NFR3: Architecture - MVVM propre.
NFR4: Persistence - SwiftData + CloudKit.
NFR5: CI/CD - Github Actions pour les tests et le build.
NFR6: Offline Capability - Full functionality without network.
NFR7: Performance - Instant UI transitions.
NFR8: Battery Efficiency - Efficient use of location services.

### Additional Requirements

**From Architecture:**
- Starter Template: Standard Xcode "App" Template + Clean MVVM Structure.
- Project Structure: App/, Core/, Features/, DesignSystem/, Resources/.
- Dependency Injection: Hybrid (Environment + Composition Root).
- Navigation: Native NavigationStack + Route Enums.
- NLP: Hybrid NaturalLanguage + NSDataDetector.
- Background: Significant Location Change + Focus Extensions.
- Testing: Swift Testing framework.

**From UX Design:**
- "Magic Switch" zero-touch context transition.
- "The Floating Card Stack" layout.
- "Kinfolk" theme (Terracotta & Sage colors, rounded fonts).
- MagicFAB for task creation.
- Optimistic UI for immediate feedback.
- Toast notifications for context switches.
- Haptic feedback and confetti for completion.
- Support for Dynamic Type and VoiceOver.

### FR Coverage Map

FR1: Epic 2 - Smart Input Intelligence
FR2: Epic 3 - Context Awareness (Geofencing)
FR3: Epic 4 - Focus & System Integration
FR4: Epic 3 - Context Awareness (Geofencing)
FR5: Epic 4 - Focus & System Integration
FR6: Epic 1 - Core Task Management (Foundation)
FR7: Epic 1 - Core Task Management (Foundation)

## Epic List

### Epic 1: Core Task Management (Foundation)
Establish the technical foundation and allow users to manually create, view, update, and delete tasks with basic metadata.
**FRs covered:** FR6, FR7.

### Epic 2: Smart Input Intelligence
Reduce friction by allowing users to create tasks using natural language.
**FRs covered:** FR1.

### Epic 3: Context Awareness (Geofencing)
Enable the "Magic Switch" by detecting user location.
**FRs covered:** FR2, FR4.

### Epic 4: Focus & System Integration
Deepen integration with iOS system features to support mental states and accessibility.
**FRs covered:** FR3, FR5.

---

## Epic 1: Core Task Management (Foundation)

Establish the technical foundation and allow users to manually create, view, update, and delete tasks with basic metadata.

### Story 1.1: Project Initialization & Structure
As a Developer, I want to initialize the Xcode project with the defined architecture and Design System, So that future development has a solid, consistent foundation.

**Acceptance Criteria:**
**Given** A fresh environment
**When** I create the new Xcode project
**Then** The directory structure matches the Architecture exactly (App, Core, Features, DesignSystem)
**And** `DesignSystem.swift` is created containing the `Color.App` and `Font.App` tokens defined in UX

### Story 1.2: Task Data Model & CloudKit Sync
As a User, I want my tasks to be saved locally and synced to iCloud, So that my data is safe and available across my devices.

**Acceptance Criteria:**
**Given** The project is initialized
**When** I create the `TaskItem` SwiftData model in `Core/Models/`
**Then** It must include properties: `id` (UUID), `title` (String), `isCompleted` (Bool), `dueDate` (Date?), `priority` (Int)
**And** The SwiftData container is initialized with CloudKit mirroring enabled

### Story 1.3: Task List View (Read)
As a User, I want to see my tasks in a clean, card-based list, So that I can quickly review what I need to do.

**Acceptance Criteria:**
**Given** The app has launched
**When** I view the main screen
**Then** I see a `TaskListView` (Features/TaskList) fetching tasks via `@Query`
**And** Tasks are displayed using a reusable `TaskCard` component with rounded corners (20px) and soft shadows

### Story 1.4: Manual Task Creation (Create)
As a User, I want to quickly add a new task manually, So that I can capture to-dos even without using smart features.

**Acceptance Criteria:**
**Given** I am on the Task List
**When** I tap the "MagicFAB" (Floating Action Button) at the bottom right
**Then** A sheet opens allowing me to enter a Title and optional Date
**And** Tapping "Save" persists the new `TaskItem` to SwiftData

### Story 1.5: Task Editing & Deletion (Update/Delete)
As a User, I want to complete, edit, or delete tasks, So that I can keep my list up to date.

**Acceptance Criteria:**
**Given** A task exists in the list
**When** I tap the circular checkbox on the card
**Then** The task is marked `isCompleted = true`
**When** I tap the card body
**Then** A detail view opens allowing me to edit the Title or Date
**When** I swipe left on the card
**Then** I can delete the task permanently

---

## Epic 2: Smart Input Intelligence

### Story 2.1: NLP Parser Service
As a Developer, I want a service that extracts dates and intent from string input, So that I can turn "Meeting Friday" into a structured Task object.

**Acceptance Criteria:**
**Given** The string "Buy milk tomorrow at 5pm"
**When** Passed to `NLPParser.parse()`
**Then** It returns a result containing the title "Buy milk" and a Date object set to tomorrow 17:00
**And** It uses `NSDataDetector` for the date extraction to ensure privacy (on-device)

### Story 2.2: Smart Input UI Integration
As a User, I want to type my task naturally in the creation sheet, So that I don't have to fiddle with date pickers.

**Acceptance Criteria:**
**Given** I am in the Add Task sheet
**When** I type "Lunch with Mom next Sunday" into the title field
**Then** The UI visually highlights "next Sunday" as a detected date token
**And** A preview shows the calculated date

---

## Epic 3: Context Awareness (Geofencing)

### Story 3.1: Location Manager & Permissions
As a User, I want to grant location permissions safely, So that the app can detect when I arrive at specific places.

**Acceptance Criteria:**
**Given** I am in the app Settings
**When** I enable "Location Features"
**Then** The app requests `When In Use` authorization
**And** If denied, the app shows a graceful explanation

### Story 3.2: Context Rules Data Model
As a User, I want to define what "Work" or "Home" means, So that the app knows where these contexts apply.

**Acceptance Criteria:**
**Given** The app is running
**When** I create a `ContextRule` model
**Then** It stores a `name`, `coordinate`, and `radius`
**And** I can save these rules to SwiftData

### Story 3.3: Geofence Trigger Logic
As a User, I want the app to know when I enter a context zone, So that it can switch my list automatically.

**Acceptance Criteria:**
**Given** A Context Rule for "Work" exists
**When** The device enters the defined radius
**Then** The `AppState` updates `currentContext` to "Work"
**And** A local notification says "Welcome to Work"

### Story 3.4: Contextual List Filtering
As a User, I want to see only tasks relevant to my current location, So that I am not distracted by unrelated to-dos.

**Acceptance Criteria:**
**Given** My current context is "Work"
**When** I view the Task List
**Then** It automatically filters to show only tasks tagged "Work"
**And** The UI theme (header color) changes to reflect the active context

---

## Epic 4: Focus & System Integration

### Story 4.1: Focus Filter Intent
As a User, I want the app to switch context when I turn on a Focus Mode, So that I don't need to rely on location alone.

**Acceptance Criteria:**
**Given** I have an iOS Focus Mode active
**When** I configure a Focus Filter for SmartTask
**Then** The app receives the intent and updates `currentContext`

### Story 4.2: Interactive Widget
As a User, I want to see my top priority task on my home screen, So that I stay focused without opening the app.

**Acceptance Criteria:**
**Given** I have pending tasks
**When** I add the SmartTask widget
**Then** It displays the top tasks for the *currently active context*
**And** I can tap a task in the widget to mark it complete
