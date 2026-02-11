//
//  TaskItem.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import Foundation
import SwiftData

@Model
final class TaskItem {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var details: String = ""
    var dueDate: Date? = nil
    var isCompleted: Bool = false
    var priority: Int = 0
    var createdAt: Date = Date()
    var category: String = "Personal"
    
    // Reminders
    var reminder24h: Bool = false
    var reminder1h: Bool = false
    var reminderAtDeadline: Bool = false
    
    // Recurrence (New in V2)
    var recurrenceInterval: String? = nil // "daily", "weekly", "monthly", "yearly"
    var recurrenceEnd: Date? = nil
    
    // Subtasks (New in V3)
    @Relationship(deleteRule: .cascade, inverse: \TaskItem.parentTask)
    var subTasks: [TaskItem] = []
    var parentTask: TaskItem? = nil
    
    init(
        id: UUID = UUID(),
        title: String,
        details: String = "",
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        priority: Int = 0,
        createdAt: Date = Date(),
        category: String = "Personal",
        reminder24h: Bool = false,
        reminder1h: Bool = false,
        reminderAtDeadline: Bool = false,
        recurrenceInterval: String? = nil,
        recurrenceEnd: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.priority = priority
        self.createdAt = createdAt
        self.category = category
        self.reminder24h = reminder24h
        self.reminder1h = reminder1h
        self.reminderAtDeadline = reminderAtDeadline
        self.recurrenceInterval = recurrenceInterval
        self.recurrenceEnd = recurrenceEnd
    }
}
