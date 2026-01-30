# Rapport de Développement SmartTask

**Date :** 22 Janvier 2026
**Version :** 1.0.0 (Prototype Avancé)
**Auteur :** Edouard Belhomme (Lead Dev & PO)

---

## 1. État des Lieux

L'application **SmartTask** est fonctionnelle et dispose d'une architecture solide (MVVM + SwiftData). Elle a dépassé le stade de simple prototype pour devenir une application "Minimum Viable Product" (MVP) avec une identité visuelle propre.

### Fonctionnalités Réalisées (Done) ✅

*   **Architecture :** MVVM, SwiftData (CloudKit Ready), Tests Unitaires.
*   **Core Features :** CRUD complet des tâches, Liste triée, Sélection multiple.
*   **Smart Input (NLP) :**
    *   Détection automatique des dates via `NSDataDetector`.
    *   Catégorisation intelligente (Travail, Courses, Santé...) via mots-clés et regex.
    *   Nettoyage automatique du titre (suppression des dates et prépositions orphelines).
*   **Contexte :**
    *   Infrastructure Geofencing (`LocationManager`) en place.
    *   Filtrage dynamique de la liste (Travail/Perso).
*   **Interface (UI/UX) :**
    *   Design moderne "Cartes" avec ombres portées.
    *   Header "Lifestyle" personnalisé (Bonjour + Date).
    *   Identité visuelle par catégorie (Couleurs + Icônes).
    *   Interaction fluide (Swipe actions, FAB, Menu contextuel).
*   **Internationalisation :**
    *   Support EN/FR via `Localizable.strings`.
    *   Nom utilisateur dynamique (stocké dans `AppStorage`).

---

## 2. Dette Technique & Points d'Attention ⚠️

*   **Localisation incomplète :** Seules les vues principales (`TaskListView`, `CategoryStyle`) utilisent les clés de traduction. Les vues `AddTaskView` et `SettingsView` contiennent encore des chaînes en dur qu'il faudra extraire.
*   **Geofencing Simulé :** Le `LocationManager` utilise des coordonnées fixes (Apple Park) pour simuler le lieu "Travail". Il manque l'interface pour laisser l'utilisateur choisir son adresse.
*   **NLP Hardcoded :** Bien que très complet, le dictionnaire de mots-clés est statique. Une évolution vers `CreateML` (Text Classification) serait plus scalable à long terme.

---

## 3. Prochaines Étapes (Roadmap) 🚀

### Priorité Haute (Must Have)
1.  **Notifications Locales :** Programmer une alerte iOS quand une tâche arrive à échéance.
2.  **Widgets :** Créer un widget pour l'écran d'accueil (Rétention utilisateur).
3.  **Finir la traduction :** Passer sur `AddTaskView` et `TaskDetailView` pour tout traduire.

### Priorité Moyenne (Nice to Have)
1.  **Map Configuration :** Vue carte pour définir "Domicile" et "Travail".
2.  **Siri Shortcuts :** Enrichir les intents (ex: "Quelles sont mes tâches urgentes ?").
3.  **Onboarding :** Un écran de bienvenue pour demander le prénom et les permissions (Loc/Notif) au premier lancement.

---

## 4. Comment reprendre le projet ?

1.  Ouvrir `SmartTask.xcodeproj`.
2.  Lancer le build (Cmd+R).
3.  Pour tester le NLP, créer une tâche : *"Envoyer le budget à la compta vendredi."*
    *   Résultat attendu : Titre = "Envoyer le budget", Date = Vendredi, Catégorie = Travail.
4.  Pour changer le nom : Menu (...) -> Paramètres.

---
*Fin du rapport.*
