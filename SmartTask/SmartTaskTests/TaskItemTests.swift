//
//  TaskItemTests.swift
//  SmartTaskTests
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import Testing
import Foundation
@testable import SmartTask

struct TaskItemTests {
    
    @Test
    func task_init_defaultValues() {
        let title = "Test Task"
        let task = TaskItem(title: title)
        
        #expect(task.title == title)
        #expect(task.isCompleted == false)
        #expect(task.category == "Personal")
        #expect(task.dueDate == nil)
        #expect(task.details == "")
        #expect(task.priority == 0)
    }

    @Test
    func task_init_customValues() {
        let id = UUID()
        let title = "Work Task"
        let date = Date()
        let category = "Work"
        let details = "Some details about the task"
        let priority = 2
        
        let task = TaskItem(
            id: id,
            title: title,
            details: details,
            dueDate: date,
            isCompleted: true,
            priority: priority,
            category: category
        )
        
        #expect(task.id == id)
        #expect(task.title == title)
        #expect(task.isCompleted == true)
        #expect(task.category == category)
        #expect(task.dueDate == date)
        #expect(task.details == details)
        #expect(task.priority == priority)
    }
}