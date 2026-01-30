# Product Requirement Document (PRD) - SmartTask

## 1. Vue d'ensemble du produit

**Nom du projet :** SmartTask
**Version :** 1.0.0
**Date :** 22 Janvier 2026
**Responsable :** Edouard Belhomme

### 1.1 Vision
Créer un assistant personnel intelligent sur iOS qui réduit la charge mentale liée à la gestion des tâches. Contrairement aux "To-Do Lists" passives, SmartTask utilise le contexte (Lieu, Temps, Focus Mode) et le langage naturel pour ne proposer que les tâches pertinentes à l'instant T.

### 1.2 Valeur Ajoutée
*   **Saisie sans friction :** Création de tâches via phrases naturelles (NLP).
*   **Affichage contextuel :** Filtrage automatique selon la géolocalisation et le mode de concentration.
*   **Privacy First :** Fonctionnement 100% local (On-Device).

---

## 2. Fonctionnalités Clés (User Stories)

### 2.1 Smart Input (NLP)
> "En tant qu'utilisateur, je veux saisir une phrase comme 'Envoyer le rapport à Michel vendredi à 14h' pour que l'application crée automatiquement la tâche avec la bonne date et le bon titre."
*   **Priorité :** Haute
*   **Tech :** `NaturalLanguage`

### 2.2 Geofencing (Contexte Spatial)
> "En tant qu'utilisateur, je veux que l'application détecte quand j'arrive au bureau pour m'afficher automatiquement ma liste 'Travail'."
*   **Priorité :** Haute
*   **Tech :** `CoreLocation`

### 2.3 Focus Filters (Contexte Système)
> "En tant qu'utilisateur, je veux que ma liste se filtre automatiquement lorsque j'active le mode 'Ne pas déranger' ou 'Travail' sur mon iPhone."
*   **Priorité :** Moyenne
*   **Tech :** `FocusFilterIntent`

### 2.4 Notifications Contextuelles
> "En tant qu'utilisateur, je veux être notifié d'une tâche uniquement lorsque je suis dans le bon contexte (Lieu/Temps) pour la réaliser."
*   **Priorité :** Moyenne

### 2.5 Widgets Adaptatifs
> "En tant qu'utilisateur, je veux voir mes tâches pertinentes directement sur l'écran d'accueil."
*   **Priorité :** Basse (Polishing)

---

## 3. Contraintes Techniques

*   **Plateforme :** iOS 17+ (SwiftUI, Swift 6).
*   **Architecture :** MVVM propre.
*   **Persistance :** SwiftData + CloudKit (Sync).
*   **Confidentialité :** Tout le traitement (NLP, Location) doit se faire en local.
*   **CI/CD :** Github Actions pour les tests et le build.

---

## 4. Roadmap & Phasing

### Phase 1 : Socle Technique (Jours 1-3)
*   Initialisation projet & Repo.
*   Architecture MVVM & SwiftData.
*   CI/CD Setup.

### Phase 2 : Core Features (Jours 4-8)
*   UI Principale (Liste, Détail, Ajout).
*   CRUD Tâches.
*   Sync iCloud.

### Phase 3 : Intelligence NLP (Jours 9-13)
*   Moteur de parsing de dates et lieux.
*   Intégration dans l'UI d'ajout.

### Phase 4 : Contexte (Jours 14-18)
*   Implémentation Geofencing (CoreLocation).
*   Intégration Focus Filters.

### Phase 5 : Polishing (Jours 19-21)
*   Widgets.
*   Intégration Siri (App Intents).
*   Tests finaux & Nettoyage.
