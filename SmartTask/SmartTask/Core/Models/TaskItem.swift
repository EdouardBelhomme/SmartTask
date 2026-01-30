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
    @Attribute(.unique) var id: UUID
    var title: String
    var details: String
    var dueDate: Date?
    var isCompleted: Bool
    var priority: Int
    var createdAt: Date
    var category: String
    
    init(
        id: UUID = UUID(),
        title: String,
        details: String = "",
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        priority: Int = 0,
        createdAt: Date = Date(),
        category: String = "Personal"
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.priority = priority
        self.createdAt = createdAt
        self.category = category
    }
}