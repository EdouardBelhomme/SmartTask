//
//  AddTaskIntent.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import AppIntents
import SwiftData
import Foundation

struct AddTaskIntent: AppIntent {
    static let title: LocalizedStringResource = "new_task_intent_title"
    static let description = IntentDescription("Crée une nouvelle tâche dans SmartTask.")
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Titre")
    var title: String?

    @Parameter(title: "Catégorie")
    var category: String?

    @MainActor
    func perform() async throws -> some IntentResult {
        let modelContext = SmartTaskApp.sharedModelContainer.mainContext
        
        let finalTitle = title ?? "Nouvelle tâche"
        
        let newTask = TaskItem(
            title: finalTitle,
            details: "",
            category: category ?? "Personal"
        )
        
        modelContext.insert(newTask)
        
        return .result(dialog: "Tâche '\(finalTitle)' ajoutée !")
    }
}