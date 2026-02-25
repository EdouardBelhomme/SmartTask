//
//  TaskCreationUITests.swift
//  SmartTaskUITests
//
//  Created by Edouard Belhomme on 16/02/2026.
//

import XCTest

@MainActor
final class TaskCreationUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testTaskCreationFlow() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--skip-onboarding")
        app.launch()

        let dateText = app.staticTexts[
            Date().formatted(date: .complete, time: .omitted).capitalized]
        XCTAssertTrue(dateText.exists, "Should be on Task List view")

        let addButton = app.buttons["addTaskDockButton"]
        XCTAssertTrue(addButton.exists, "Add button should exist")
        addButton.tap()

        let titleField = app.textFields["taskTitleField"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2.0), "Title field should appear")

        let taskTitle = "Buy Milk \(UUID().uuidString.prefix(4))"
        titleField.tap()
        titleField.typeText(taskTitle)

        let saveButton = app.buttons["saveTaskButton"]
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after typing")
        saveButton.tap()

        let taskCell = app.staticTexts[taskTitle]
        XCTAssertTrue(
            taskCell.waitForExistence(timeout: 3.0), "Newly created task should appear in the list")
    }
}
