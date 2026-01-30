//
//  SmartTaskShortcuts.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import AppIntents

struct SmartTaskShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddTaskIntent(),
            phrases: [
                "Ajouter une tâche dans \(.applicationName)",
                "Nouvelle tâche dans \(.applicationName)",
                "Créer une tâche dans \(.applicationName)",
                "Add a task in \(.applicationName)",
                "New task in \(.applicationName)",
                "Create a task in \(.applicationName)"
            ],
            shortTitle: "Nouvelle Tâche",
            systemImageName: "plus.circle"
        )
    }
}
