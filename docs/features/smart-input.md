# Smart Input — Moteur NLP

## Vue d'ensemble

Le **Smart Input** est le moteur d'analyse du langage naturel (NLP) de SmartTask. Il permet de créer des tâches à partir de phrases en langage courant, en détectant automatiquement la **date**, la **catégorie**, la **récurrence** et les **sous-tâches**.

**Fichier source :** `Core/Services/NLPParser.swift` (478 lignes)

---

## Pipeline de traitement complet

```mermaid
sequenceDiagram
    participant U as 👤 Utilisateur
    participant TV as AddTaskView
    participant P as NLPParser
    participant DD as NSDataDetector<br/>(Apple)
    participant NLT as NLTagger<br/>(Apple)
    participant NLE as NLEmbedding<br/>(Apple)

    U->>TV: Saisit "Réunion client lundi 9h"
    TV->>P: parse(text)

    rect rgb(240, 248, 255)
        Note over P,DD: Couche 1 — Extraction temporelle
        P->>DD: NSDataDetector(types: .date)
        DD->>DD: Match "lundi 9h"
        DD-->>P: Date(lundi, 09:00)
        P->>P: Retire "lundi 9h" du titre
    end

    rect rgb(255, 245, 238)
        Note over P,NLT: Couche 2a — Keyword matching
        P->>P: categoryAnchors["Work"]["fr"]
        P->>P: Regex \\bclient\\b → match !
        P-->>P: Catégorie = "Work" ✅
    end

    rect rgb(245, 245, 255)
        Note over P,NLE: Couche 2b — Embeddings (si pas de keyword)
        P->>NLT: enumerateTags(.lexicalClass)
        NLT-->>P: Noms: ["réunion"], Verbes: []
        P->>NLE: NLEmbedding.wordEmbedding(for: .french)
        P->>NLE: distance("réunion", "travail")
        NLE-->>P: 0.45 (< 0.7 → confirme Work)
    end

    rect rgb(240, 255, 240)
        Note over P,NLT: Couche 3 — Récurrence
        P->>P: Patterns FR: "tous les jours", "chaque mardi"...
        P->>P: Patterns EN: "every day", "weekly"...
        P-->>P: Aucune récurrence détectée
    end

    rect rgb(255, 250, 240)
        Note over P,NLT: Couche 4 — Split Titre / Détails
        P->>NLT: enumerateTags(unit: .word)
        NLT-->>P: Mot 1-5 → titre, preposition forte → split
        P->>P: normalizeText() → "Réunion client"
    end

    P-->>TV: ParsedTask(title: "Réunion client",<br/>date: lundi 9h, category: "Work")
    TV-->>U: Pickers mis à jour automatiquement
```

---

## Architecture interne du NLPParser

```mermaid
flowchart TB
    subgraph Input["📝 Entrée"]
        Text["Texte brut de l'utilisateur"]
    end

    subgraph Layer1["Couche 1 : Extraction de date"]
        DD["NSDataDetector (.date)"]
        DateResult["Date extraite"]
        CleanTitle["Titre nettoyé (sans date)"]
    end

    subgraph Layer2["Couche 2 : Détection de catégorie"]
        KW["Keyword Matching<br/>(Dictionnaire multilangue)"]
        WE["Word Embeddings<br/>(NLEmbedding + NLTagger)"]
        CatResult["Catégorie détectée"]
    end

    subgraph Layer3["Couche 3 : Détection de récurrence"]
        RP["RegEx Patterns<br/>(FR + EN + ES + DE)"]
        Strip["Nettoyage marqueurs<br/>(stripRecurrenceMarkers)"]
        RecResult["Intervalle détecté"]
    end

    subgraph Layer4["Couche 4 : Structuration"]
        Split["splitTitleAndDetails<br/>(NLTagger .lexicalClass)"]
        Norm["normalizeText<br/>(trim, capitalize, deduplicate)"]
    end

    subgraph Output["📦 Sortie"]
        PT["ParsedTask<br/>title + details + date<br/>+ category + recurrence"]
    end

    Text --> DD
    DD --> DateResult
    DD --> CleanTitle
    CleanTitle --> KW
    KW -->|"Match ?"| CatResult
    KW -->|"Pas de match"| WE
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

## Détail des couches

### Couche 1 — Extraction temporelle (`NSDataDetector`)

Utilise `NSDataDetector` avec le type `.date` pour extraire automatiquement les expressions temporelles :

| Langue   | Exemples reconnus                              |
| -------- | ---------------------------------------------- |
| Français | "vendredi à 14h", "demain matin", "le 15 mars" |
| Anglais  | "next Monday at 9am", "tomorrow", "March 15th" |

La date extraite est automatiquement retirée du titre de la tâche pour garder un titre propre.

---

### Couche 2 — Détection de catégorie (2 étapes)

#### Étape 1 : Keyword Matching (prioritaire)

Dictionnaire multilangue (`categoryAnchors`) avec recherche par `\b` (word boundary) :

| Catégorie    | FR                                                           | EN                                                       |
| ------------ | ------------------------------------------------------------ | -------------------------------------------------------- |
| **Work**     | travail, bureau, réunion, projet, client, mail, présentation | work, meeting, office, project, deadline, report, client |
| **Personal** | maison, ami, famille, ménage, cuisine, poubelle, linge       | home, friend, family, clean, cook, laundry               |
| **Shopping** | acheter, courses, supermarché, pain, lait, liste             | buy, grocery, store, bread, milk, list                   |
| **Health**   | médecin, santé, sport, pharmacie, dentiste, gym              | doctor, health, gym, workout, dentist, pharmacy          |

**Langues supportées :** FR, EN, ES, DE

#### Étape 2 : Word Embeddings (fallback sémantique)

Si aucun keyword ne matche :

```mermaid
flowchart LR
    A["Texte"] --> B["NLTagger<br/>(.lexicalClass)"]
    B --> C["Extraire noms + verbes"]
    C --> D["NLEmbedding<br/>.wordEmbedding(for: lang)"]
    D --> E["Calcul distance<br/>mot ↔ chaque ancre"]
    E --> F{distance < 0.7 ?}
    F -->|Oui| G["✅ Catégorie confirmée"]
    F -->|Non| H{distance < 0.8 ?}
    H -->|Oui| I["⚠️ Catégorie candidate"]
    H -->|Non| J["❌ Pas de catégorie"]

    style G fill:#81B29A,color:#fff
    style I fill:#F2CC8F,color:#000
    style J fill:#E07A5F,color:#fff
```

---

### Couche 3 — Détection de récurrence

Patterns RegEx multilangues :

| Intervalle | FR                                           | EN                                      |
| ---------- | -------------------------------------------- | --------------------------------------- |
| `daily`    | "tous les jours", "chaque jour", "quotidien" | "every day", "daily", "each day"        |
| `weekly`   | "chaque semaine", "tous les mardis"          | "every week", "weekly", "every Tuesday" |
| `monthly`  | "tous les mois", "chaque mois", "mensuel"    | "every month", "monthly"                |
| `yearly`   | "tous les ans", "chaque année", "annuel"     | "every year", "yearly", "annually"      |

Les marqueurs de récurrence sont **automatiquement retirés** du titre après détection.

---

### Couche 4 — Séparation titre / détails

Le parser scinde intelligemment le texte en titre et détails via `NLTagger` :

1. Les 5 premiers mots forment toujours le titre
2. Au-delà, une **préposition forte** (`pour`, `avec`, `afin`, `with`, `for`, `to`) déclenche la séparation
3. Les articles et déterminants (`de`, `le`, `the`, `my`) ne déclenchent pas de séparation

---

## Détection de sous-tâches

```mermaid
flowchart TD
    A["Texte saisi"] --> B{Contient des bullets ?<br/>- • [ ] *}
    B -->|Oui| C["Extraire titre<br/>(première ligne sans bullet)"]
    C --> D["Extraire items bulletés"]
    D --> E{>= 2 items ?}
    E -->|Oui| F["✅ Titre parent + sous-tâches"]
    E -->|Non| G["❌ Pas de sous-tâches"]

    B -->|Non| H{Contient : suivi de , ou ; ?}
    H -->|Oui| I["Split sur : → titre + reste"]
    I --> J["Split reste sur , ou ;"]
    J --> K{>= 2 items ?}
    K -->|Oui| F
    K -->|Non| G
    H -->|Non| G
```

### Format bullet list

```
Courses du matin :
- Pain
- Lait
- Beurre
```

→ Titre parent : "Courses du matin", 3 sous-tâches

### Format inline

```
Courses : pain, lait, beurre
```

→ Même résultat. Minimum **2 items** requis.

---

## Multi-tâches (`parseComplexIntent`)

```mermaid
flowchart LR
    A["Phrase complète"] --> B["NLTagger<br/>détecte conjonctions"]
    B --> C{Conjonction trouvée ?<br/>et / and / ensuite / then}
    C -->|Oui| D{>= 5 chars<br/>de chaque côté ?}
    D -->|Oui| E["Split en segments"]
    D -->|Non| F["Garder comme un seul"]
    C -->|Non| F
    E --> G["parse() chaque segment"]
    F --> G
    G --> H["Propager récurrence<br/>globale si détectée"]
    H --> I["[ParsedTask]"]
```

**Exemple :** `"Envoyer le rapport et appeler le client lundi"`
→ 2 `ParsedTask`, les deux avec la date du lundi

---

## Structure de sortie

```swift
struct ParsedTask {
    var title: String       // Titre nettoyé (sans date ni récurrence)
    var details: String?    // Détails extraits (après préposition)
    var date: Date?         // Date/heure détectée
    var category: String?   // "Work", "Personal", "Shopping", "Health"
    var recurrence: String? // "daily", "weekly", "monthly", "yearly"
}
```
