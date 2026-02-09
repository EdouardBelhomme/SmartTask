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
    
    // Reminders avec valeurs par défaut explicites pour la migration
    var reminder24h: Bool = false
    var reminder1h: Bool = false
    var reminderAtDeadline: Bool = false
    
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
        reminderAtDeadline: Bool = false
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
    }
}
