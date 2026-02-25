# Smart Input — NLP Engine

## Overview

The **Smart Input** is SmartTask's natural language processing (NLP) engine. It enables task creation from natural language phrases, automatically detecting **date**, **category**, **recurrence**, and **subtasks**.

**Source file:** `Core/Services/NLPParser.swift` (478 lines)

---

## Full Processing Pipeline

```mermaid
sequenceDiagram
    participant U as 👤 User
    participant TV as AddTaskView
    participant P as NLPParser
    participant DD as NSDataDetector<br/>(Apple)
    participant NLT as NLTagger<br/>(Apple)
    participant NLE as NLEmbedding<br/>(Apple)

    U->>TV: Types "Client meeting Monday 9am"
    TV->>P: parse(text)

    rect rgb(240, 248, 255)
        Note over P,DD: Layer 1 — Temporal Extraction
        P->>DD: NSDataDetector(types: .date)
        DD->>DD: Match "Monday 9am"
        DD-->>P: Date(Monday, 09:00)
        P->>P: Removes "Monday 9am" from title
    end

    rect rgb(255, 245, 238)
        Note over P,NLT: Layer 2a — Keyword Matching
        P->>P: categoryAnchors["Work"]["en"]
        P->>P: Regex \\bclient\\b → match!
        P-->>P: Category = "Work" ✅
    end

    rect rgb(245, 245, 255)
        Note over P,NLE: Layer 2b — Embeddings (if no keyword match)
        P->>NLT: enumerateTags(.lexicalClass)
        NLT-->>P: Nouns: ["meeting"], Verbs: []
        P->>NLE: NLEmbedding.wordEmbedding(for: .english)
        P->>NLE: distance("meeting", "work")
        NLE-->>P: 0.45 (< 0.7 → confirms Work)
    end

    rect rgb(240, 255, 240)
        Note over P,NLT: Layer 3 — Recurrence
        P->>P: EN patterns: "every day", "weekly"...
        P->>P: FR patterns: "tous les jours", "chaque mardi"...
        P-->>P: No recurrence detected
    end

    rect rgb(255, 250, 240)
        Note over P,NLT: Layer 4 — Title / Details Split
        P->>NLT: enumerateTags(unit: .word)
        NLT-->>P: Words 1-5 → title, strong preposition → split
        P->>P: normalizeText() → "Client meeting"
    end

    P-->>TV: ParsedTask(title: "Client meeting",<br/>date: Monday 9am, category: "Work")
    TV-->>U: Pickers auto-updated
```

---

## Internal Architecture

```mermaid
flowchart TB
    subgraph Input["📝 Input"]
        Text["Raw user text"]
    end

    subgraph Layer1["Layer 1: Date Extraction"]
        DD["NSDataDetector (.date)"]
        DateResult["Extracted date"]
        CleanTitle["Cleaned title (without date)"]
    end

    subgraph Layer2["Layer 2: Category Detection"]
        KW["Keyword Matching<br/>(Multilingual dictionary)"]
        WE["Word Embeddings<br/>(NLEmbedding + NLTagger)"]
        CatResult["Detected category"]
    end

    subgraph Layer3["Layer 3: Recurrence Detection"]
        RP["RegEx Patterns<br/>(FR + EN + ES + DE)"]
        Strip["Marker cleanup<br/>(stripRecurrenceMarkers)"]
        RecResult["Detected interval"]
    end

    subgraph Layer4["Layer 4: Structuring"]
        Split["splitTitleAndDetails<br/>(NLTagger .lexicalClass)"]
        Norm["normalizeText<br/>(trim, capitalize, deduplicate)"]
    end

    subgraph Output["📦 Output"]
        PT["ParsedTask<br/>title + details + date<br/>+ category + recurrence"]
    end

    Text --> DD
    DD --> DateResult
    DD --> CleanTitle
    CleanTitle --> KW
    KW -->|"Match?"| CatResult
    KW -->|"No match"| WE
    WE -->|"distance < 0.7"| CatResult
    Text --> RP
    RP --> RecResult
    RP --> Strip
    CleanTitle --> Split
    Split --> Norm
    Norm --> PT
    DateResult --> PT
    CatResult --> PT
    RecResult --> PT

    style Layer1 fill:#E3F2FD,stroke:#1976D2
    style Layer2 fill:#FFF3E0,stroke:#F57C00
    style Layer3 fill:#E8F5E9,stroke:#388E3C
    style Layer4 fill:#F3E5F5,stroke:#7B1FA2
```

---

## Layer Details

### Layer 1 — Temporal Extraction (`NSDataDetector`)

Uses `NSDataDetector` with `.date` type to automatically extract time expressions:

| Language | Recognized Examples                            |
| -------- | ---------------------------------------------- |
| French   | "vendredi à 14h", "demain matin", "le 15 mars" |
| English  | "next Monday at 9am", "tomorrow", "March 15th" |

The extracted date is automatically removed from the task title to keep it clean.

---

### Layer 2 — Category Detection (2 steps)

#### Step 1: Keyword Matching (priority)

Multilingual dictionary (`categoryAnchors`) with `\b` (word boundary) search:

| Category     | FR                                                           | EN                                                       |
| ------------ | ------------------------------------------------------------ | -------------------------------------------------------- |
| **Work**     | travail, bureau, réunion, projet, client, mail, présentation | work, meeting, office, project, deadline, report, client |
| **Personal** | maison, ami, famille, ménage, cuisine, poubelle, linge       | home, friend, family, clean, cook, laundry               |
| **Shopping** | acheter, courses, supermarché, pain, lait, liste             | buy, grocery, store, bread, milk, list                   |
| **Health**   | médecin, santé, sport, pharmacie, dentiste, gym              | doctor, health, gym, workout, dentist, pharmacy          |

**Supported languages:** FR, EN, ES, DE

#### Step 2: Word Embeddings (semantic fallback)

If no keyword matches:

```mermaid
flowchart LR
    A["Text"] --> B["NLTagger<br/>(.lexicalClass)"]
    B --> C["Extract nouns + verbs"]
    C --> D["NLEmbedding<br/>.wordEmbedding(for: lang)"]
    D --> E["Calculate distance<br/>word ↔ each anchor"]
    E --> F{distance < 0.7?}
    F -->|Yes| G["✅ Category confirmed"]
    F -->|No| H{distance < 0.8?}
    H -->|Yes| I["⚠️ Category candidate"]
    H -->|No| J["❌ No category"]

    style G fill:#81B29A,color:#fff
    style I fill:#F2CC8F,color:#000
    style J fill:#E07A5F,color:#fff
```

---

### Layer 3 — Recurrence Detection

Multilingual RegEx patterns:

| Interval  | FR                                           | EN                                      |
| --------- | -------------------------------------------- | --------------------------------------- |
| `daily`   | "tous les jours", "chaque jour", "quotidien" | "every day", "daily", "each day"        |
| `weekly`  | "chaque semaine", "tous les mardis"          | "every week", "weekly", "every Tuesday" |
| `monthly` | "tous les mois", "chaque mois", "mensuel"    | "every month", "monthly"                |
| `yearly`  | "tous les ans", "chaque année", "annuel"     | "every year", "yearly", "annually"      |

Recurrence markers are **automatically removed** from the title after detection.

---

### Layer 4 — Title / Details Split

The parser intelligently splits text into title and details via `NLTagger`:

1. The first 5 words always form the title
2. Beyond that, a **strong preposition** (`pour`, `avec`, `afin`, `with`, `for`, `to`) triggers the split
3. Articles and determiners (`de`, `le`, `the`, `my`) do not trigger a split

---

## Subtask Detection

```mermaid
flowchart TD
    A["Input text"] --> B{Contains bullets?<br/>- • [ ] *}
    B -->|Yes| C["Extract title<br/>(first line without bullet)"]
    C --> D["Extract bulleted items"]
    D --> E{>= 2 items?}
    E -->|Yes| F["✅ Parent title + subtasks"]
    E -->|No| G["❌ No subtasks"]

    B -->|No| H{Contains : followed by , or ;?}
    H -->|Yes| I["Split on : → title + rest"]
    I --> J["Split rest on , or ;"]
    J --> K{>= 2 items?}
    K -->|Yes| F
    K -->|No| G
    H -->|No| G
```

### Bullet list format

```
Morning groceries:
- Bread
- Milk
- Butter
```

→ Parent title: "Morning groceries", 3 subtasks

### Inline format

```
Groceries: bread, milk, butter
```

→ Same result. Minimum **2 items** required.

---

## Multi-task Parsing (`parseComplexIntent`)

```mermaid
flowchart LR
    A["Full sentence"] --> B["NLTagger<br/>detects conjunctions"]
    B --> C{Conjunction found?<br/>et / and / ensuite / then}
    C -->|Yes| D{>= 5 chars<br/>on each side?}
    D -->|Yes| E["Split into segments"]
    D -->|No| F["Keep as single task"]
    C -->|No| F
    E --> G["parse() each segment"]
    F --> G
    G --> H["Propagate global<br/>recurrence if detected"]
    H --> I["[ParsedTask]"]
```

**Example:** `"Send the report and call the client Monday"`
→ 2 `ParsedTask`, both with Monday's date

---

## Output Structure

```swift
struct ParsedTask {
    var title: String       // Cleaned title (without date or recurrence)
    var details: String?    // Extracted details (after preposition)
    var date: Date?         // Detected date/time
    var category: String?   // "Work", "Personal", "Shopping", "Health"
    var recurrence: String? // "daily", "weekly", "monthly", "yearly"
}
```
