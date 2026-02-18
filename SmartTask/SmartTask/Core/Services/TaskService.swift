//
//  TaskService.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 10/02/2026.
//

import Foundation
import SwiftData
import WidgetKit

@MainActor
/// Service responsible for managing Task CRUD operations and state transitions.
/// Handles recurrence logic, parent-child relationships, and SwiftData persistence.
final class TaskService {
    static let shared = TaskService()

    private let widgetReloader: WidgetReloading

    private init(widgetReloader: WidgetReloading = RealWidgetReloader()) {
        self.widgetReloader = widgetReloader
    }

    static func create(with reloader: WidgetReloading) -> TaskService {
        return TaskService(widgetReloader: reloader)
    }

    // MARK: - Core Logic

    /// Single entry point for toggling task completion.
    /// Handles: parent↔child sync, recurrence spawn, save.
    /// Note: Callers are responsible for notification scheduling/cancellation.
    func toggleCompletion(_ task: TaskItem, in context: ModelContext) {
        let newState = !task.isCompleted
        task.isCompleted = newState

        if newState {

            task.reminder24h = false
            task.reminder1h = false
            task.reminderAtDeadline = false

            for child in task.subTasks {
                if !child.isCompleted {
                    child.isCompleted = true
                }
            }

            if let parent = task.parentTask {
                if parent.subTasks.allSatisfy(\.isCompleted) {
                    parent.isCompleted = true
                    parent.reminder24h = false
                    parent.reminder1h = false
                    parent.reminderAtDeadline = false

                    if let interval = parent.recurrenceInterval, !interval.isEmpty {
                        spawnNextRecurringTask(from: parent, interval: interval, in: context)
                    }
                }
            }

            if task.parentTask == nil,
                let interval = task.recurrenceInterval, !interval.isEmpty
            {
                spawnNextRecurringTask(from: task, interval: interval, in: context)
            }
        } else {

            for child in task.subTasks {
                if child.isCompleted {
                    child.isCompleted = false
                }
            }

            if let parent = task.parentTask, parent.isCompleted {
                parent.isCompleted = false
            }
        }

        do {
            try context.save()
        } catch {
            print("❌ Failed to save after toggling completion: \(error)")
        }
        widgetReloader.reloadAllTimelines()
    }

    /// Marks a task as completed and spawns the next occurrence if it's a recurring task.
    /// - Parameters:
    ///   - task: The task to complete.
    ///   - context: The SwiftData ModelContext.
    /// Marks a task as completed and spawns the next occurrence if it's a recurring task.
    ///
    /// - Parameters:
    ///   - task: The task entity to complete.
    ///   - context: The SwiftData context used for saving changes.
    func completeTask(_ task: TaskItem, in context: ModelContext) {
        task.isCompleted = true
        task.reminder24h = false
        task.reminder1h = false
        task.reminderAtDeadline = false

        if let interval = task.recurrenceInterval, !interval.isEmpty {
            spawnNextRecurringTask(from: task, interval: interval, in: context)
        }

        do {
            try context.save()
        } catch {
            print("❌ Failed to save context after completing task: \(error)")
        }
    }

    /// Creates the next instance of a recurring task.
    private func spawnNextRecurringTask(
        from task: TaskItem, interval: String, in context: ModelContext
    ) {
        guard let currentDueDate = task.dueDate else { return }

        guard let nextDate = calculateNextDate(from: currentDueDate, interval: interval) else {
            print("⚠️ Could not calculate next date for interval: \(interval)")
            return
        }

        if let end = task.recurrenceEnd, nextDate > end {
            return
        }

        let newTask = TaskItem(
            title: task.title,
            details: task.details,
            dueDate: nextDate,
            isCompleted: false,
            priority: task.priority,
            createdAt: Date(),
            category: task.category,

            reminder24h: false,
            reminder1h: false,
            reminderAtDeadline: false,
            recurrenceInterval: task.recurrenceInterval,
            recurrenceEnd: task.recurrenceEnd
        )

        context.insert(newTask)
        print("🔁 Spawned recurring task: \(newTask.title) for \(nextDate)")
    }

    private func calculateNextDate(from date: Date, interval: String) -> Date? {
        let calendar = Calendar.current
        var component = DateComponents()

        switch interval.lowercased() {
        case "daily":
            component.day = 1
        case "weekly":
            component.day = 7
        case "monthly":
            component.month = 1
        case "yearly":
            component.year = 1
        default:
            return nil
        }

        return calendar.date(byAdding: component, to: date)
    }
}
