//
//  TaskItemTests.swift
//  SmartTaskTests
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import XCTest
import SwiftData
@testable import SmartTask

final class TaskItemTests: XCTestCase {

    func test_init_defaultValues() {
        // Given
        let title = "Test Task"
        
        // When
        let task = TaskItem(title: title)
        
        // Then
        XCTAssertEqual(task.title, title)
        XCTAssertFalse(task.isCompleted)
        XCTAssertEqual(task.category, "Personal")
        XCTAssertNil(task.dueDate)
        XCTAssertEqual(task.details, "")
        XCTAssertEqual(task.priority, 0)
        XCTAssertNotNil(task.id)
    }
    
    func test_init_customValues() {
        // Given
        let id = UUID()
        let title = "Work Task"
        let date = Date()
        let category = "Work"
        let details = "Some details about the task"
        let priority = 2
        
        // When
        let task = TaskItem(
            id: id,
            title: title,
            details: details,
            dueDate: date,
            isCompleted: true,
            priority: priority,
            category: category
        )
        
        // Then
        XCTAssertEqual(task.id, id)
        XCTAssertEqual(task.title, title)
        XCTAssertTrue(task.isCompleted)
        XCTAssertEqual(task.category, category)
        XCTAssertEqual(task.dueDate, date)
        XCTAssertEqual(task.details, details)
        XCTAssertEqual(task.priority, priority)
    }
}
