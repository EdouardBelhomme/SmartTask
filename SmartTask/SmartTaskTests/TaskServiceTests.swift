//
//  TaskServiceTests.swift
//  SmartTaskTests
//
//  Created by Edouard Belhomme on 16/02/2026.
//

import Foundation
import SwiftData
import Testing

@testable import SmartTask

@MainActor
struct TaskServiceTests {

    init() {
    }

    func createContainer() throws -> ModelContainer {
        let schema = Schema([TaskItem.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: config)
    }

    @Test
    func task_completion_simple() throws {
        let container = try createContainer()
        let context = container.mainContext
        let service = TaskService.create(with: MockWidgetReloader())

        let task = TaskItem(title: "Buy Milk")
        context.insert(task)

        service.toggleCompletion(task, in: context)

        #expect(task.isCompleted == true)
        #expect(task.reminder24h == false)  // Should be cleared
    }

    @Test
    func task_completion_recurrence_daily() async throws {
        let container = try createContainer()
        let context = container.mainContext
        let service = TaskService.create(with: MockWidgetReloader())

        let today = Date()
        let task = TaskItem(
            title: "Daily Standup",
            dueDate: today,
            recurrenceInterval: "Daily"
        )
        context.insert(task)

        service.toggleCompletion(task, in: context)

        #expect(task.isCompleted == true)

        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate<TaskItem> { $0.title == "Daily Standup" && !$0.isCompleted }
        )
        let tasks = try context.fetch(descriptor)

        #expect(tasks.count == 1)
        let newTask = tasks.first!
        #expect(newTask.dueDate! > today)  // Should be tomorrow
        #expect(newTask.recurrenceInterval == "Daily")
    }

    @Test
    func task_completion_parent_child_sync() throws {
        let container = try createContainer()
        let context = container.mainContext
        let service = TaskService.create(with: MockWidgetReloader())

        let parent = TaskItem(title: "Parent Task")
        let child1 = TaskItem(title: "Child 1")
        let child2 = TaskItem(title: "Child 2")

        context.insert(parent)
        parent.subTasks.append(child1)
        parent.subTasks.append(child2)

        service.toggleCompletion(parent, in: context)

        #expect(parent.isCompleted == true)
        #expect(child1.isCompleted == true)
        #expect(child2.isCompleted == true)

        service.toggleCompletion(child1, in: context)

        #expect(child1.isCompleted == false)
        #expect(parent.isCompleted == false)  // Logic: Parent is not done if subtask is open
    }

    @Test
    func task_completion_all_children_completes_parent() throws {
        let container = try createContainer()
        let context = container.mainContext
        let service = TaskService.create(with: MockWidgetReloader())

        let parent = TaskItem(title: "Project")
        let child = TaskItem(title: "Task A")

        context.insert(parent)
        parent.subTasks.append(child)

        service.toggleCompletion(child, in: context)

        #expect(child.isCompleted == true)
        #expect(parent.isCompleted == true)  // Single child done -> Parent done
    }
}
