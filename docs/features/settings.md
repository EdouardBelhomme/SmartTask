# Paramètres

## Vue d'ensemble

L'écran des paramètres (`SettingsView`) permet de configurer le thème visuel, gérer les lieux sauvegardés, et modifier le profil utilisateur.

**Fichiers sources :** `Features/Settings/SettingsView.swift`, `Features/Settings/LocationSettingsView.swift`

---

## Sections

### Profil utilisateur

- Modification du nom (stocké dans `UserProfile` via SwiftData)
- Le nom est affiché dans le header de la `TaskListView`

### Sélection du thème

L'utilisateur choisit parmi 4 thèmes. Le changement est immédiat et global.

| Thème         | Primary   | Secondary |
| ------------- | --------- | --------- |
| 🧱 Terracotta | `#E07A5F` | `#81B29A` |
| 🌊 Ocean      | `#2A6CB5` | `#5BA4CF` |
| 🌅 Sunset     | `#E76F51` | `#E9C46A` |
| 🌲 Forest     | `#2D6A4F` | `#52B788` |

Le thème est persisté dans `UserDefaults` (App Group) sous la clé `"selectedTheme"` et lu par `AppTheme.current`.

### Gestion des lieux

`LocationSettingsView` permet de :

- Visualiser les lieux sauvegardés
- Modifier un lieu existant (ouvre une carte)
- Supprimer un lieu
- Ajouter un nouveau lieu

Chaque modification met à jour les geofences via `LocationManager.updateGeofences()`.

---

## Stockage

| Donnée          | Mécanisme                 | Clé               |
| --------------- | ------------------------- | ----------------- |
| Nom utilisateur | SwiftData (`UserProfile`) | —                 |
| Thème           | `@AppStorage` (App Group) | `selectedTheme`   |
| Lieux           | `UserDefaults` (JSON)     | `saved_locations` |
