---
stepsCompleted: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]
inputDocuments: ['_bmad-output/project-context.md', 'docs/PRD.md', 'projetHUB.md']
---

# UX Design Specification SmartTask

**Author:** Edouard
**Date:** 2026-01-27

---

## Executive Summary

### Project Vision

SmartTask is an intelligent, privacy-first iOS assistant that reduces cognitive load by filtering tasks based on the user's real-time context (Location, Focus Mode). It transforms the static to-do list into a dynamic, proactive tool that shows only relevant tasks, enabling users to focus on what matters now without friction.

### Target Users

Busy professionals and students who manage mixed responsibilities (work, personal, errands) and feel overwhelmed by traditional, cluttered task managers. They are likely comfortable with iOS features (Focus Modes) and value efficiency, privacy (on-device processing), and seamless automation.

### Key Design Challenges

-   **Trust in Automation:** Ensuring users feel in control even when the app automatically filters content. The UI must clearly communicate current context states.
-   **Configuration Friction:** Making the setup of Geofences and Focus Modes simple and engaging, rather than a chore.
-   **NLP Feedback:** Providing immediate, clear visual confirmation that natural language input has been parsed correctly (dates, tags).

### Design Opportunities

-   **Contextual Theming:** Using visual cues (color themes, ambient backgrounds) to reflect the active context (Work vs. Personal), reinforcing the user's mental state.
-   **Magical Interactions:** delighting users with fluid animations when context switches or tasks are auto-categorized.
-   **Positive Empty States:** Designing "Zero Inbox" states that celebrate focus and clarity rather than just showing emptiness.

## Core User Experience

### Defining Experience

The core experience revolves around **contextual relevance**. The user's primary action is checking their list, and the app's primary duty is to ensure that list is already filtered to their current physical or mental state. The secondary core action is **effortless capture**, allowing users to dump thoughts quickly and trust the system to organize them.

### Platform Strategy

-   **Platform:** iOS Native (SwiftUI) targeting iOS 17+.
-   **Interaction:** Touch-first, with heavy reliance on background system services (Location, Focus).
-   **Connectivity:** Offline-first architecture. Core features (NLP, Geofencing) must function without internet.
-   **Ecosystem:** Deep integration with Apple ecosystem features (Siri, Widgets, Focus Filters).

### Effortless Interactions

-   **Zero-Touch Filtering:** Lists switch automatically based on geofence entry/exit or Focus Mode activation.
-   **Natural Language Capture:** Users type or say tasks naturally (e.g., "Buy milk tomorrow"), and the system parses intent, date, and category instantly.
-   **Smart Defaults:** If context is ambiguous, the app intelligently defaults to "Personal" or "All" based on time of day.

### Critical Success Moments

-   **First Auto-Switch:** The moment the user arrives at a location and sees the app has already switched contexts.
-   **Accurate Parsing:** When a complex sentence is instantly converted into a structured task with correct metadata.
-   **Context Confidence:** The user trusts the app enough to *not* check the "All Tasks" list, knowing important items will surface when needed.

### Experience Principles

1.  **Anticipate, Don't Ask:** The system should proactively adapt to the user's environment rather than requiring manual configuration for every switch.
2.  **Input Speed is King:** Reducing the friction of capturing a task is paramount. Every tap saved is a win.
3.  **Privacy as a Feature:** On-device processing isn't just for security; it ensures speed and reliability even offline.
4.  **Context is Content:** The interface should subtly morph (visual cues) to reflect the active context, grounding the user in their current reality.

## Desired Emotional Response

### Primary Emotional Goals

**Serene Productivity.** SmartTask aims to replace the anxiety of a never-ending to-do list with a sense of calm control. The user should feel "unburdened" and supported by an intelligent system that understands their context.

### Emotional Journey Mapping

-   **Onboarding:** Curiosity and hope that this tool will reduce mental clutter.
-   **Context Switch:** Delight and "Magic" when the app adapts automatically.
-   **Task Completion:** Satisfaction and a sense of lightness.
-   **Review:** Confidence that nothing important has been missed.

### Micro-Emotions

-   **Calm:** Fostered by the warm, "Kinfolk-style" palette and uncluttered interface.
-   **Trust:** Built through transparent feedback on why the view changed (e.g., "Arrived at Home").
-   **Warmth:** Created by organic shapes, soft shadows, and welcoming typography.

### Design Implications

-   **Color:** Use the defined "Terracotta & Sage" palette to evoke natural warmth, avoiding cold "tech blue" defaults.
-   **Animation:** Implement fluid transitions for context switches to make them feel natural, not jarring.
-   **Typography:** Use rounded, heavy fonts for headers to feel friendly and approachable.
-   **Feedback:** Use haptic feedback and visual flourishes (confetti) to make task completion physically satisfying.

### Emotional Design Principles

1.  **Calm over Clutter:** Every screen should breathe. If it doesn't add value *right now*, hide it.
2.  **Technology that Hugs:** The AI features should feel like a helpful friend, not a cold robot.
3.  **Celebrate Progress:** Visually reward the user for what they *have* done, rather than stressing them with what's left.

## UX Pattern Analysis & Inspiration

### Inspiring Products Analysis

-   **Things 3:** Revered for its tactile, fluid interactions and the "Magic Plus" button that transforms task creation into a playful act.
-   **Notion:** Admired for its clean, block-based structure that manages complexity without overwhelming the user.
-   **Apple Reminders:** The benchmark for native integration and simplicity within the ecosystem.

### Transferable UX Patterns

-   **Magic Input Button (Things 3):** A dynamic FAB that allows creating tasks specifically where needed (e.g., dragging to a date).
-   **Natural Language Parsing (Fantastical):** Immediate visual feedback as the user types, highlighting date/time/context in real-time.
-   **Contextual Sidebar:** A familiar iOS navigation pattern to manually switch contexts if automation is overridden.

### Anti-Patterns to Avoid

-   **Gesture-Only Navigation:** Avoiding critical actions hidden behind undiscoverable swipes.
-   **Notification Fatigue:** Strictly limiting notifications to the active context to build trust.
-   **Deep Hierarchies:** Avoiding complex folder structures in favor of flat, context-driven lists.

### Design Inspiration Strategy

**Adopt:** The concept of a "Magic Input" that feels physical and fun to use.
**Adapt:** The "List View" paradigm, transforming it into a "Context View" that changes automatically.
**Avoid:** The cold, spreadsheet-like density of some power-user tools; keep the "Kinfolk" warmth.

## Design System Foundation

### 1.1 Design System Choice

**Hybrid "Themed Native" (SwiftUI + Custom Theme)**

We will utilize native SwiftUI components as the structural foundation but overlay a strong, custom visual theme to achieve the desired "Kinfolk/Warm" aesthetic without the overhead of a fully custom UI framework.

### Rationale for Selection

-   **Development Speed:** Essential for a solo developer on a 21-day timeline. SwiftUI provides the fastest route to a functional UI.
-   **Platform Fidelity:** Ensures the app feels "at home" on iOS while still having a unique personality.
-   **Performance:** Native components are optimized for scrolling, accessibility, and system integration (Dynamic Type, Dark Mode).

### Implementation Approach

-   **Centralized Tokens:** A `DesignSystem.swift` file will house all color, font, and spacing constants.
-   **ViewModifiers:** Reusable styles for "Glass Cards," "Primary Buttons," and "Headers" to ensure consistency.
-   **Semantic Colors:** Colors will be defined by usage (e.g., `Color.Brand.primary`, `Color.Background.warm`) rather than raw hex values in views.

### Customization Strategy

-   **Typography:** Exclusively use **San Francisco Rounded**. Heavy weights for headers, medium for body text.
-   **Palette:** The "Terracotta & Sage" palette will replace standard system blues.
-   **Shapes:** Heavy use of `RoundedRectangle(cornerRadius: 20+, style: .continuous)` to create a soft, organic feel.

## 2. Core User Experience

### 2.1 Defining Experience

**"The Magic Switch"**
The defining interaction of SmartTask is the **zero-touch context transition**. Unlike traditional apps where users must manually navigate folders, SmartTask's interface morphs automatically based on the user's physical location or system Focus Mode. The "Wow" moment is unlocking the phone at the grocery store and seeing the shopping list immediately, without having to navigate.

### 2.2 User Mental Model

Users mentally compartmentalize their lives (Work vs. Personal vs. Errands). SmartTask aligns with this by treating these not just as "lists" but as **distinct modes**. The mental model is: "When I put on my work hat, my phone puts on its work interface."

### 2.3 Success Criteria

-   **Zero Friction:** The context switch must happen in the background. If the user has to open the app to trigger the switch, the magic is lost.
-   **Clear State:** The user must never be confused about *which* context is active. Visual cues (color, headers) must be unmistakable.
-   **Easy Override:** The "Magic Switch" must be easily reversible. If the user wants to see "All Tasks," it should be one tap away.

### 2.4 Novel UX Patterns

**Passive Navigation:**
We are introducing a pattern where navigation happens *to* the user, rather than *by* the user. This requires careful design to avoid feeling loss of control. The novelty lies in the **proactive** nature of the interface.

### 2.5 Experience Mechanics

1.  **Trigger:** System-level event (Geofence entry/exit or Focus Mode change).
2.  **System Response:**
    -   App updates "Current Context" state.
    -   Widget updates to show top task from new context.
    -   App UI refreshes task list filter.
    -   UI theme (accent color) shifts to match context (e.g., Blue for Work, Terracotta for Personal).
3.  **User Feedback:** When opening the app, a subtle animation ("Magic Dust" or slide transition) confirms the new state, along with a clear textual indicator (e.g., "📍 Work Mode Active").

## Visual Design Foundation

### Color System & Theming

**Themable Architecture**
To provide personalization, we will implement a robust theming system. All colors in the app will be accessed via semantic variables (e.g., `Theme.current.primary`) rather than static colors.

**Theme Options:**

1.  **"Kinfolk" (Default):** Warm Creme background with Terracotta and Sage accents. Evokes calm and home.
2.  **"Midnight" (High Contrast):** Deep Navy background with Electric Blue and Neon accents. Evokes focus and energy.
3.  **"Natural" (Organic):** Mist Gray background with Forest Green and Earth tones. Evokes grounding and balance.

**Semantic Color Slots (Required for all themes):**
-   `background`: The main canvas color.
-   `cardBackground`: Contrast color for task items.
-   `primary`: Key actions (FAB).
-   `text`: Main readability layer.
-   `contextWork` / `contextPersonal` / `contextShopping` / `contextHealth`: Distinct colors for categorization.

### Typography System

**Typeface:** **SF Pro Rounded**
We will exclusively use the rounded system font to soften the technology and make the interface feel more human and less "spreadsheet-like."

**Hierarchy:**
-   **Display (Context Title):** Large Title, Heavy weight.
-   **Headings (Task Titles):** Title 3, Semibold.
-   **Body (Notes):** Body, Regular.
-   **Caption (Metadata):** Caption 1, Medium (uppercase for tags).

### Spacing & Layout Foundation

**The "Breathable Card" Layout**
-   **Grid:** 8px baseline.
-   **Margins:** Generous 24px horizontal margins.
-   **Corners:** 20px-24px continuous curves (super-rounded).
-   **Elevation:** Soft, diffuse shadows (Blur 15px, Y 8px, Opacity 10%) to lift content gently off the warm background.

### Accessibility Considerations

-   **Contrast:** Ensure the Terracotta and Sage colors meet AA standards against the Creme background.
-   **Dynamic Type:** Fully support dynamic type scaling for all text elements.
-   **Touch Targets:** All interactive elements (especially the "Magic Button") must be at least 44x44pt.

## Design Direction Decision

### Design Directions Explored

We explored variations ranging from high-density lists to immersive, color-drenched interfaces.
-   **Card Stack:** Distinct, elevated cards for each task.
-   **Clean List:** Minimalist lines, higher density.
-   **Immersive Context:** Full-screen color shifts.
-   **Floating Action:** Unique bottom-bar navigation.

### Chosen Direction

**"The Floating Card Stack"**
We are proceeding with a hybrid of the Card Stack layout and the Floating Action focus.

-   **Layout:** Vertical stack of "Kinfolk" cards (rounded, soft shadow) on a warm background.
-   **Navigation:** A prominent, floating "Magic Button" (Terracotta) anchored at the bottom right, with a minimal bottom bar for context switching if automation fails.
-   **Visuals:** Warm Creme background, Sage/Terracotta accents used as semantic indicators on the cards themselves (tags/borders) rather than overwhelming the whole screen.

### Design Rationale

-   **Clarity:** Cards visually separate tasks, reducing the "wall of text" anxiety.
-   **Focus:** The floating button draws the eye immediately to the "Add Task" action, reducing friction.
-   **Warmth:** This direction best supports the "Serene Productivity" goal by using whitespace and soft shadows to create a calm rhythm.

### Implementation Approach

-   **Components:** We will build a reusable `TaskCard` component and a `FloatingActionButton` overlay.
-   **Layout:** `ScrollView` with `LazyVStack` will handle the card stack efficiently.
-   **Theming:** The `DesignSystem.swift` will drive the corner radii and shadow values to ensure the "soft" feel is consistent.

## User Journey Flows

### 1. The "Magic Capture" Flow

This flow emphasizes speed and trust. The user dumps a thought, and the system instantly structures it.

```mermaid
graph TD
    A[Tap Magic Button] --> B{Input Mode}
    B -->|Keyboard| C[Type Natural Language]
    B -->|Voice| D[Dictate Task]
    C --> E{Real-time Parsing}
    D --> E
    E -->|Detect Date| F[Highlight Date Token]
    E -->|Detect Context| G[Highlight Context Token]
    E -->|Ambiguous| H[Suggest Default]
    F --> I[Preview Structured Task]
    G --> I
    I --> J[Tap 'Add']
    J --> K[Task Flies to Stack]
    K --> L[Toast: 'Added to Work']
```

### 2. The Auto-Context Switch

This passive flow manages the user's focus without manual intervention.

```mermaid
graph TD
    A[System Event: Location Change] --> B{Is App Active?}
    B -->|Yes| C[Trigger UI Transition]
    B -->|No| D[Update State in Background]
    C --> E[Animate Theme Change]
    C --> F[Filter Task List]
    C --> G[Show Toast: 'Arrived at Work']
    D --> H[Next App Launch]
    H --> I[Show New Context State]
```

### Journey Patterns

**Navigation Patterns:**
-   **Floating Action:** Always-accessible primary action for capture.
-   **Toast Notifications:** Non-intrusive confirmation for background actions (context switches).

**Decision Patterns:**
-   **Smart Defaults:** The system always guesses the context first, but allows a one-tap override.

**Feedback Patterns:**
-   **Token Highlighting:** Visual confirmation that the NLP "understood" specific words.
-   **Physics:** Tasks physically "fly" into their lists to reinforce where they went.

### Flow Optimization Principles

1.  **Optimistic UI:** Show the task as added immediately, process database writes in background.
2.  **Passive Education:** Use the "Toast" on context switch to teach the user *why* the list changed, building trust in the automation.

## Component Strategy

### Design System Components

We will rely on SwiftUI's robust primitives for layout and standard controls, applying our "Kinfolk" theme via `ViewModifiers`.
-   **Containers:** `VStack`, `HStack`, `ZStack`, `LazyVStack`.
-   **Inputs:** `TextField` (styled), `DatePicker`.
-   **Navigation:** `NavigationStack`.

### Custom Components

#### TaskCard
**Purpose:** The atomic unit of the interface. Displays task info and allows quick completion.
**Anatomy:**
-   Container: Rounded rectangle (`cornerRadius: 20`), white background, soft shadow.
-   Left Edge: Colored strip indicating Context (Sage/Terracotta).
-   Left Content: Custom circular checkbox.
-   Center Content: Task Title (Semibold), Date (Caption + Icon).
**States:**
-   *Active:* Full opacity, clean text.
-   *Completed:* 50% opacity, strikethrough title, checked box.
-   *Overdue:* Date text turns red.

#### MagicFAB (Floating Action Button)
**Purpose:** Primary trigger for task creation.
**Anatomy:**
-   Circle (`64x64`), "Primary" gradient background.
-   Icon: Large white "Plus" symbol.
-   Position: Fixed bottom-right, floating above content.
**Interaction:**
-   *Tap:* Expands into the `NaturalLanguageInput` sheet or overlay.
-   *Scroll:* Hides/Shrinks on scroll down, reappears on scroll up (optional polish).

#### ContextHeader
**Purpose:** Orient the user in their current mode.
**Anatomy:**
-   Large Title ("Work", "Home") in Heavy Rounded font.
-   Subtitle: Date or "Next up".
-   Background: Subtle gradient or solid color matching the context.

### Component Implementation Strategy

1.  **Atomic Design:** Build `Checkbox`, `Tag`, and `CardBackground` as atoms first.
2.  **Composition:** Assemble atoms into `TaskCard`.
3.  **Theming:** All components will read from `DesignSystem.swift` tokens, ensuring dark mode and theme switching work automatically.

### Implementation Roadmap

**Phase 1 - Core Components:**
-   `TaskCard` (Essential for the list).
-   `MagicFAB` (Essential for input).
-   `ContextTabs` (For manual switching).

**Phase 2 - Supporting Components:**
-   `NaturalLanguageInput` (The highlighting text field).
-   `ContextHeader` (Dynamic titles).

**Phase 3 - Enhancement Components:**
-   `ConfettiView` (For completion delight).
-   `EmptyStateIllustration` (For positive reinforcement).

## UX Consistency Patterns

### Feedback Patterns

**The "Quiet Confidence" Model**
Since SmartTask automates context switching, feedback must be visible but non-intrusive.

-   **Context Switch:** A non-modal "Toast" pill appears at the top of the screen for 3 seconds. It states the new context (e.g., "📍 Work Mode") and the background theme shifts subtly.
-   **Task Completion:**
    -   *Visual:* The task fades out and moves to the bottom or disappears. Confetti bursts from the checkbox.
    -   *Haptic:* A crisp `UINotificationFeedbackGenerator().notificationOccurred(.success)`.
-   **NLP Parsing:** As the user types, detected entities (dates, times) turn into colored "tokens" immediately, confirming understanding without a "submit" action.

### Empty State Patterns

**Celebratory Silence**
An empty state is a goal, not a lack of data.

-   **Visual:** A large, calming illustration (e.g., a plant, a coffee cup) in the center.
-   **Copy:** Affirming text like "All caught up," "Enjoy your evening," or "Ready for tomorrow."
-   **Action:** A secondary button to "View All Tasks" is available but not prominent, preventing the urge to fill the void.

### Navigation Patterns

**Contextual Anchor**
-   **Primary:** The app acts as a single-view dashboard that changes content around the user.
-   **Manual Override:** A horizontal scroll of "Context Chips" (Pills) at the top allows manual switching. The active context pill is highlighted in its semantic color.
-   **Detail View:** Tapping a task opens a modal sheet (not a full push navigation) to maintain context.

## Responsive Design & Accessibility

### Responsive Strategy

**iOS Ecosystem Adaptation**
SmartTask is designed as a universal iOS app.

-   **iPhone (Compact Width):** Vertical "Card Stack" with a single-column layout. Navigation happens via the bottom "Magic Button" and top horizontal context pills.
-   **iPad (Regular Width):** Transforms into a **Sidebar Navigation** layout. Contexts (Work, Personal) move to the left sidebar. The task list occupies the center. Task details can open in a right-side inspector panel or modal sheet, utilizing the screen real estate.

### Breakpoint Strategy

We will use SwiftUI's native Size Classes (`horizontalSizeClass`):
-   **.compact:** Use Mobile Layout (Stack + Top Pills).
-   **.regular:** Use Tablet Layout (Sidebar + List + Detail).

### Accessibility Strategy

**WCAG AA Compliance**
-   **Dynamic Type:** The "Card Stack" layout must support Dynamic Type up to `accessibilityExtraLarge` without breaking. Cards will expand vertically to accommodate larger text.
-   **VoiceOver:** Every custom component (especially the "Magic FAB") must have explicit `accessibilityLabel` and `accessibilityHint` descriptions (e.g., "Add Task, double tap to open input").
-   **Color Contrast:** Ensure the "Terracotta" action color has sufficient contrast against the "Creme" background. If not, provide a "High Contrast" alternative in settings.
-   **Reduce Motion:** Respect the system setting to disable the "flying task" and "confetti" animations, replacing them with simple cross-dissolves.

### Testing Strategy

-   **Simulator:** Test on iPhone SE (smallest) and iPad Pro 12.9" (largest) to ensure layout robustness.
-   **Accessibility Inspector:** Use Xcode's tool to audit tap targets and label coverage.
-   **Environment Overrides:** Manually toggle "Dark Mode" and "Huge Text" during development to catch layout breaks early.
-   **Device Testing:** Test on iPhone 15 Pro (physical) and iPhone 17 Pro (simulator).