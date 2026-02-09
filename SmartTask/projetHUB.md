# Fiche descriptive de projet Hub

## Nom du projet

**SmartTask**

## Contexte et but du projet

**Origine :** Les applications de "To-Do List" classiques sont passives : elles affichent une liste interminable de tâches mélangées (pro, perso, courses) peu importe le moment ou l'endroit, créant une charge mentale inutile pour l'utilisateur.

**But :** Développer un assistant personnel intelligent et contextuel sur iOS. Le but est de réduire la friction de saisie grâce au traitement du langage naturel (NLP) et de n'afficher à l'utilisateur que les tâches réalisables à l'instant T, en se basant sur sa localisation et son mode de concentration (Focus Mode).

**Usage final :** Une application iOS native, tournant en local (Privacy First), capable de s'adapter automatiquement au rythme de vie de l'utilisateur sans configuration complexe.

## Porteur(s) du projet

**Edouard Belhomme** – Lead Developer iOS & Product Owner (Projet Solo)

* **Rôle :** Responsable de l'intégralité du cycle de vie de l'application : conception de l'architecture logicielle (SwiftUI/SwiftData), développement des fonctionnalités natives (NLP, CoreLocation), mise en place de la CI (Github Actions) et assurance qualité.

## Objectif fonctionnel

*Lister les fonctionnalités majeures sous la forme de user story :*

* **Création en Langage Naturel (NLP) :**
> « En tant qu'utilisateur, je veux saisir une phrase complexe (ex: "Envoyer le rapport à Michel vendredi à 14h") et que l'application détecte automatiquement le titre, la date, l'heure et le contexte pour créer la tâche sans que je remplisse un formulaire manuellement. »


* **Automatisation du Contexte (Geofencing) :**
> « En tant qu'utilisateur, je veux que l'application détecte automatiquement ma position géographique (ex: arrivée au bureau) pour basculer seule dans le mode d'affichage "Travail" et m'afficher les tâches correspondantes. »


* **Réorganisation Dynamique (Focus Filters) :**
> « En tant qu'utilisateur, je veux que ma liste de tâches se filtre et se réorganise automatiquement dès que j'active un "Mode de Concentration" iOS (ex: "Ne pas déranger"), pour prioriser ce qui est urgent. »


* **Notifications Contextuelles :**
> « En tant qu'utilisateur, je souhaite recevoir une notification uniquement lorsque je suis dans le bon contexte pour réaliser l'action (Lieu ou Temps), avec la possibilité de valider la tâche directement depuis la notification. »


* **Widgets Adaptatifs :**
> « En tant qu'utilisateur, je veux consulter mes prochaines tâches directement sur mon écran d'accueil via des Widgets qui changent visuellement selon le moment de la journée. »



## Environnement technique / technologique

**Environnement de développement :**

* **IDE :** Xcode 26.2
* **Matériel :** MacBook Pro / iPhone 15 Pro
* **CI/CD :** Github Actions (Workflow de build et test automatisé).

**Stack Technique (Native iOS) :**

* **Langage :** Swift
* **Interface :** SwiftUI
* **Persistance :** SwiftData en mode local strict (Privacy First). Aucune donnée ne quitte l'appareil.
* **Tests :** Stratégie hybride utilisant **Swift Testing** pour la logique métier (Unit Tests) et **XCTest** pour les parcours utilisateurs (UI Tests).

**Frameworks Système Clés :**

* `NaturalLanguage` : Pour l'analyse syntaxique locale.
* `CoreLocation` : Pour la gestion du Geofencing.
* `AppIntents` : Pour l'intégration Siri et Raccourcis.
* `FocusFilterIntent` : Pour la réaction aux modes de concentration.

## Description du livrable

Le livrable sera un **repository GitHub** contenant le projet Xcode complet.

* **L'application :** Fonctionnelle, signée pour tourner sur un appareil physique (iPhone personnel).
* **Code Source :** Architecture propre (MVVM ou TCA), commentée et testée.
* **Documentation :** Un fichier `README.md` expliquant l'installation et les choix d'architecture.
* **Suites de Tests :** Tests unitaires (**Swift Testing**) validant la logique de parsing et de filtrage, et tests d'interface (**XCTest**) validant le tunnel d'Onboarding et la navigation.

## Organisation et temporalité

**Estimation globale : 42 XP** (21 jours de développement)

**Phase 1 : Socle Technique & Architecture (3 jours)**

* **Parties :** Initialisation du projet Xcode 26, configuration CI/CD Github Actions, mise en place de l'architecture MVVM et conception du schéma de données SwiftData (Mode Local).
* **Dépendances :** Aucune. C'est la fondation du projet.
* **Planification :** Jours 1 à 3.

**Phase 2 : Core Features & Interface (5 jours)**

* **Parties :** Développement des vues SwiftUI principales (Liste, Ajout), implémentation du CRUD (Create, Read, Update, Delete) avec persistance locale SwiftData.
* **Dépendances :** Nécessite la validation du modèle de données (Phase 1).
* **Planification :** Jours 4 à 8.

**Phase 3 : Intelligence & NLP (5 jours)**

* **Parties :** Développement du moteur de parsing `NaturalLanguage` (extraction dates/lieux) et intégration dans le formulaire d'ajout rapide.
* **Dépendances :** Peut être développé en parallèle de la Phase 2, mais nécessite le modèle de données (Phase 1) pour sauvegarder les résultats interprétés.
* **Planification :** Jours 9 à 13.

**Phase 4 : Contexte Système (Geofencing & Focus) (5 jours)**

* **Parties :** Implémentation `CoreLocation` (détection entrée/sortie zone), gestion des permissions et intégration des `FocusFilterIntent` pour filtrer la liste selon le mode iOS actif.
* **Dépendances :** Bloquante pour la Phase 5. Nécessite une interface fonctionnelle (Phase 2) pour visualiser les effets du filtrage.
* **Planification :** Jours 14 à 18.

**Phase 5 : Extensions & Polishing (3 jours)**

* **Parties :** Création des Widgets (Homescreen), intégration Siri (App Intents), tests finaux (Swift Testing & XCTest) et nettoyage du code.
* **Dépendances :** Nécessite que toute la logique métier (Phases 3 et 4) soit stable pour être exposée dans les Widgets.
* **Planification :** Jours 19 à 21.
