# Fiche descriptive de projet Hub

## Nom du projet

**SmartTask**

## Contexte et but du projet

**Origine :** Les applications de "To-Do List" classiques sont passives : elles affichent une liste interminable de tâches mélangées (pro, perso, courses) peu importe le moment ou l'endroit, créant une charge mentale inutile pour l'utilisateur.

**But :** Développer un assistant personnel intelligent et contextuel sur iOS. Le but est de réduire la friction de saisie grâce au traitement du langage naturel (NLP) et de n'afficher à l'utilisateur que les tâches réalisables à l'instant T, en se basant sur sa localisation et son mode de concentration (Focus Mode).

**Usage final :** Une application iOS native, tournant en local (Privacy First), capable de s'adapter automatiquement au rythme de vie de l'utilisateur sans configuration complexe.

## Porteur(s) du projet

**Edouard Belhomme** – Lead Developer iOS & Product Owner (Projet Solo)

- **Rôle :** Responsable de l'intégralité du cycle de vie de l'application : conception de l'architecture logicielle (SwiftUI/SwiftData), développement des fonctionnalités natives (NLP, CoreLocation), mise en place de la CI (Github Actions) et assurance qualité.

## Objectif fonctionnel

_Lister les fonctionnalités majeures sous la forme de user story :_

- **Saisie Naturelle (NLP) :**

  > « En tant qu'utilisateur, je veux que l'application comprenne le langage naturel complexe (ex: "Réunion client chaque lundi à 9h") pour extraire automatiquement les métadonnées sans effort. »

- **Réactivité d'Interface (Feedback temps-réel) :**

  > « En tant qu'utilisateur, je veux que l'interface réagisse **instantanément** à ma saisie (surlignage des dates, changement de catégorie) pour me confirmer visuellement que ma demande est bien comprise avant validation. »

- **Création de Tâches Multiples (Batch) :**

  > « En tant qu'utilisateur, je veux pouvoir saisir plusieurs actions dans une seule phrase (ex: "Acheter du lait et sortir les poubelles") et que l'application détecte la conjonction pour créer automatiquement **deux tâches distinctes**. »

- **Stratégie de Rappels Intelligents :**

  > « En tant qu'utilisateur, je veux que la définition d'une date d'échéance active automatiquement une **stratégie de notifications progressive** (24h avant, 1h avant, et à l'heure pile) sans configuration manuelle. »

- **Détection des Sous-tâches :**

  > « En tant qu'utilisateur, je veux pouvoir coller une liste à puces ou saisir une phrase structurée pour que l'application génère automatiquement une **tâche principale et ses sous-tâches**. »

- **Récurrence Naturelle :**

  > « En tant qu'utilisateur, je veux définir la répétition de mes tâches directement via le langage naturel (ex: "Tous les premiers lundis du mois") pour automatiser mon planning. »

- **Filtrage Automatique (Geofencing) :**

  > « En tant qu'utilisateur, je veux que l'application détecte quand j'arrive au "Bureau" pour **filtrer automatiquement** ma liste et ne m'afficher que les tâches professionnelles. »

- **Notifications de Zone (Context Alert) :**

  > « En tant qu'utilisateur, je veux recevoir une **notification proactive** dès que j'entre dans un lieu pertinent (ex: Supermarché) si j'ai des tâches à y faire, pour ne rien oublier. »

- **Configuration Visuelle des Lieux :**

  > « En tant qu'utilisateur, je veux pouvoir définir et visualiser mes zones sur une **carte interactive** avec ajustement dynamique du rayon, pour une précision maximale. »

- **Onboarding Guidé :**

  > « En tant qu'utilisateur, je veux être guidé lors du premier lancement pour configurer mes lieux et permissions, afin que l'application soit opérationnelle immédiatement. »

- **Widgets Harmonisés (Thèmes) :**

  > « En tant qu'utilisateur, je veux que mes Widgets respectent le **thème visuel** choisi dans l'application (Terracotta, Océan...) pour une esthétique cohérente sur mon écran d'accueil. »

- **Widgets Interactifs (Actions) :**

  > « En tant qu'utilisateur, je veux pouvoir **cocher une tâche** directement depuis mon écran d'accueil via un Widget, sans avoir besoin d'ouvrir l'application. »

- **Personnalisation Visuelle (Thèmes) :**

  > « En tant qu'utilisateur, je veux pouvoir choisir parmi des thèmes harmonieux (Terracotta, Océan, Forêt) qui adaptent **l'ensemble des couleurs** de l'interface. »

- **Interface Liquid Glass (iOS 26) :**

  > « En tant qu'utilisateur, je veux que l'interface adopte l'esthétique **Liquid Glass** d'iOS 26 avec des surfaces translucides et des effets de profondeur natifs, pour une expérience moderne et cohérente avec le système. »

- **Architecture Locale (Privacy First) :**

  > « En tant qu'utilisateur, je veux avoir l'assurance que mes données de position et mes tâches ne quittent **jamais mon appareil** (Offline First & Local Storage). »

## Environnement technique / technologique

**Environnement de développement :**

- **IDE :** Xcode 26.2
- **Matériel :** MacBook Pro / iPhone 15 Pro
- **CI/CD :** Github Actions (Workflow de build et test automatisé).

**Stack Technique (Native iOS) :**

- **Langage :** Swift
- **Interface :** SwiftUI
- **Persistance :** SwiftData en mode local strict (Privacy First). Aucune donnée ne quitte l'appareil.
- **Tests :** Stratégie hybride utilisant **Swift Testing** pour la logique métier (Unit Tests) et **XCTest** pour les parcours utilisateurs (UI Tests).

**Frameworks Système Clés :**

- `NaturalLanguage` : Pour l'analyse syntaxique locale.
- `CoreLocation` : Pour la gestion du Geofencing.
- `WidgetKit` : Pour les Widgets interactifs et thématiques.

## Description du livrable

Le livrable principal est l'**Application SmartTask** elle-même, accompagnée d'une **Présentation** et d'une **Démonstration Fonctionnelle**.

- **L'Application (Produit) :** Démonstration sur simulateur (iPhone 17 Pro) ou appareil physique, mettant en avant l'UX et les fonctionnalités contextuelles.
- **Support Technique :** Le code source est disponible sur GitHub à titre de référence pour l'évaluation de la qualité technique (Architecture, Tests, Documentation).
- **Documentation :** Un fichier `README.md` et un dossier `docs/` complet pour comprendre les choix d'implémentation.

## Organisation et temporalité

**Estimation globale : 70 XP** (35 jours de développement)

**Phase 1 : Socle Technique & Architecture (3 jours)**

- **Parties :**
  - Initialisation du projet Xcode 26.
  - Configuration du workflow CI/CD Github Actions.
  - Mise en place de l'architecture MVVM.
  - Conception du schéma de données SwiftData (Mode Local).
- **Dépendances :** Aucune.
- **Planification :** Jours 1 à 3.

**Phase 2 : Core Features & Interface (6 jours)**

- **Parties :**
  - Développement des vues SwiftUI principales (Liste, Ajout).
  - Implémentation complexe du CRUD (Create, Read, Update, Delete).
  - Gestion des relations techniques Parent-Enfant (Sous-tâches).
  - Gestion des états d'interface et animations.
- **Dépendances :** Nécessite une bonne compréhension du cycle de vie SwiftUI/SwiftData.
- **Planification :** Jours 4 à 9.

**Phase 3 : Intelligence & NLP (7 jours)**

- **Parties :**
  - Recherche algorithmique pour le moteur de parsing.
  - Implémentation manuelle des RegEx (dates, heures, fréquences).
  - Gestion des récurrences complexes.
  - Calibration du moteur de détection hybride (Mots-clés + Embeddings).
- **Dépendances :** Phase critique nécessitant de nombreux tests unitaires et ajustements.
- **Planification :** Jours 10 à 16.

**Phase 4 : Contexte Système & Geofencing (6 jours)**

- **Parties :**
  - Implémentation du monitoring `CoreLocation`.
  - Gestion fine des permissions (Always vs WhenInUse).
  - Tests terrain et debugging du déclenchement en arrière-plan.
  - Logique de filtrage automatique de la liste selon le lieu.
- **Dépendances :** Forte complexité liée aux contraintes système d'iOS.
- **Planification :** Jours 17 à 22.

**Phase 5 : Expérience Utilisateur & Polishing (5 jours)**

- **Parties :**
  - Configuration des App Groups pour le partage de données.
  - Création des Widgets Interactifs (AppIntents).
  - Implémentation du système de Thèmes dynamique.
  - Parcours d'Onboarding complet et stabilisation.
- **Dépendances :** Intégration finale de tous les modules.
- **Planification :** Jours 23 à 27.

**Phase 6 : Stabilisation CI & Filtrage par Deadline (1 jour)**

- **Parties :**
  - Diagnostic et correction du timeout CI (refactoring `TaskService` avec Dependency Injection pour isoler `WidgetCenter` des tests).
  - Implémentation du filtre des tâches en fonction de la deadline.
- **Dépendances :** Phase 1 (CI) et Phase 2 (Core Features).
- **Planification :** Jour 28.

**Phase 7 : Calendrier Intégré (6 jours)**

- **Parties :**
  - Vue **Mois** : Grille calendrier avec indicateurs visuels (dots) par catégorie, navigation mois précédent/suivant.
  - Vue **Jour** : Liste des tâches du jour sélectionné avec timeline.
  - Vue **Semaine** : Vue 7 jours style Calendrier natif iOS.
  - Vue **Année** : 12 mini-mois avec densité visuelle des tâches.
  - Polish : Animations de transition entre vues, intégration dans la navigation principale.
- **Dépendances :** Phase 2 (Core Features) et Phase 6 (Filtrage par Deadline).
- **Planification :** Jours 29 à 34.

**Phase 8 : Intégration iOS 26 Liquid Glass (1 jour)**

- **Parties :**
  - Adoption de l'API native SwiftUI `.glassEffect()` (iOS 26) sur l'ensemble des surfaces de l'application.
  - Application du style `.regular` (verre translucide) sur les cartes de tâches (`TaskCard`), l'en-tête de progression (`ProgressHeaderView`) et le dock de navigation (`FloatingDock`).
  - Application du style `.clear` (verre subtil) sur les puces de filtrage (`FilterChip`), les puces de priorité/catégorie (`PriorityChip`, `CategoryChip`) et les conteneurs du calendrier (Semaine, Mois, Année).
  - Refactoring du `AdaptiveCardBackground` : ajout de `.clipShape()` avant `.glassEffect()` pour un rendu correct du strip de catégorie sur les cartes.
  - Remplacement des arrière-plans solides des flèches de navigation du calendrier par `.glassEffect(.clear, in: .circle)`.
- **Dépendances :** Phase 5 (UX & Polishing) et Phase 7 (Calendrier).
- **Planification :** Jour 35.
