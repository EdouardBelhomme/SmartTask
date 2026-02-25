//
//  CompleteTaskIntent.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import AppIntents
import Foundation
import SwiftData
import WidgetKit

struct CompleteTaskIntent: AppIntent {
    static let title: LocalizedStringResource = "complete_task_intent"

    @Parameter(title: "ID")
    var taskId: String

    init() { self.taskId = "" }
    init(taskId: UUID) { self.taskId = taskId.uuidString }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard
            let groupURL = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.com.belhomme.SmartTask")
        else {
            return .result()
        }

        if !FileManager.default.fileExists(atPath: groupURL.path) {
            try? FileManager.default.createDirectory(
                at: groupURL, withIntermediateDirectories: true)
        }

        let storeURL = groupURL.appendingPathComponent("SmartTask.sqlite")
        let container = try ModelContainer(
            for: TaskItem.self, configurations: ModelConfiguration(url: storeURL))

        let fetchDescriptor = FetchDescriptor<TaskItem>()
        let tasks = try container.mainContext.fetch(fetchDescriptor)

        if let taskToComplete = tasks.first(where: { $0.id.uuidString == taskId }) {
            taskToComplete.isCompleted = true

            for child in taskToComplete.subTasks {
                child.isCompleted = true
            }
            try container.mainContext.save()
            WidgetCenter.shared.reloadAllTimelines()
        }

        return .result()
    }
}
