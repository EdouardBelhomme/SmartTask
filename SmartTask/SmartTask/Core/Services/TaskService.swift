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
final class TaskService {
    static let shared = TaskService()
    
    private init() {}
    
    // MARK: - Unified Completion Toggle
    
    /// Single entry point for toggling task completion.
    /// Handles: parent↔child sync, recurrence spawn, save.
    /// Note: Callers are responsible for notification scheduling/cancellation.
    func toggleCompletion(_ task: TaskItem, in context: ModelContext) {
        let newState = !task.isCompleted
        task.isCompleted = newState
        
        if newState {
            // --- COMPLETING ---
            task.reminder24h = false
            task.reminder1h = false
            task.reminderAtDeadline = false
            
            // If parent: propagate completion to all children
            for child in task.subTasks {
                if !child.isCompleted {
                    child.isCompleted = true
                }
            }
            
            // If child: check if all siblings are now done → auto-complete parent
            if let parent = task.parentTask {
                if parent.subTasks.allSatisfy(\.isCompleted) {
                    parent.isCompleted = true
                    parent.reminder24h = false
                    parent.reminder1h = false
                    parent.reminderAtDeadline = false
                    // Spawn recurrence for the parent
                    if let interval = parent.recurrenceInterval, !interval.isEmpty {
                        spawnNextRecurringTask(from: parent, interval: interval, in: context)
                    }
                }
            }
            
            // Recurrence on task itself (only root tasks)
            if task.parentTask == nil,
               let interval = task.recurrenceInterval, !interval.isEmpty {
                spawnNextRecurringTask(from: task, interval: interval, in: context)
            }
        } else {
            // --- UNCOMPLETING ---
            
            // If parent: propagate uncomplete to all children
            for child in task.subTasks {
                if child.isCompleted {
                    child.isCompleted = false
                }
            }
            
            // If child: parent must also uncomplete
            if let parent = task.parentTask, parent.isCompleted {
                parent.isCompleted = false
            }
        }
        
        do {
            try context.save()
        } catch {
            print("❌ Failed to save after toggling completion: \(error)")
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
    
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
