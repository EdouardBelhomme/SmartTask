//
//  TaskService.swift
//  SmartTask
//
//  Created by BMad Agent on 10/02/2026.
//

import Foundation
import SwiftData

@MainActor
final class TaskService {
    static let shared = TaskService()
    
    private init() {}
    
    /// Marks a task as completed and spawns the next occurrence if it's a recurring task.
    /// - Parameters:
    ///   - task: The task to complete.
    ///   - context: The SwiftData ModelContext.
    func completeTask(_ task: TaskItem, in context: ModelContext) {
        task.isCompleted = true
        task.reminder24h = false
        task.reminder1h = false
        task.reminderAtDeadline = false
        
        // Note: Notification cleanup is handled by the calling view/context
        
        // Check for recurrence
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
    private func spawnNextRecurringTask(from task: TaskItem, interval: String, in context: ModelContext) {
        guard let currentDueDate = task.dueDate else { return }
        
        guard let nextDate = calculateNextDate(from: currentDueDate, interval: interval) else {
            print("⚠️ Could not calculate next date for interval: \(interval)")
            return
        }
        
        // Check if next date is beyond recurrenceEnd (if set)
        if let end = task.recurrenceEnd, nextDate > end {
            return
        }
        
        // Create new task
        let newTask = TaskItem(
            title: task.title,
            details: task.details,
            dueDate: nextDate,
            isCompleted: false,
            priority: task.priority,
            createdAt: Date(), // Created now
            category: task.category,
            // By default, do we re-enable reminders? Yes, likely.
            reminder24h: false, // User likely wants to set them manually or inherit? Let's default false to avoid spam unless logic dictates otherwise.
            reminder1h: false,
            reminderAtDeadline: false,
            recurrenceInterval: task.recurrenceInterval, // Chain the recurrence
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
            component.day = 7 // or weekOfYear = 1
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
