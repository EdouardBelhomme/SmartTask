//
//  CalendarNavigationUITests.swift
//  SmartTaskUITests
//
//  Created by SmartTask UI Tests.
//

import XCTest

@MainActor
final class CalendarNavigationUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCalendarNavigation() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--skip-onboarding")
        app.launchArguments += ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR"]
        app.launch()

        // 1. We start on Task List by default. Let's find the Calendar button in the Dock
        let calendarDockButton = app.buttons["calendarDockButton"]
        XCTAssertTrue(
            calendarDockButton.waitForExistence(timeout: 2.0),
            "Calendar button should exist in the dock")

        // 2. Tap it
        calendarDockButton.tap()

        // 3. Verify we are on the Calendar Main View (it has a title "Calendrier")
        let calendarTitle = app.staticTexts["Calendrier"]
        XCTAssertTrue(
            calendarTitle.waitForExistence(timeout: 2.0), "The Calendar view should appear")

        // 4. Verify the segmented picker exists
        let daySegment = app.buttons["Jour"]
        let weekSegment = app.buttons["Sem"]
        let monthSegment = app.buttons["Mois"]
        let yearSegment = app.buttons["Année"]

        XCTAssertTrue(daySegment.waitForExistence(timeout: 2.0))
        XCTAssertTrue(weekSegment.exists)
        XCTAssertTrue(monthSegment.exists)
        XCTAssertTrue(yearSegment.exists)

        // 5. Test switching to Year View
        yearSegment.tap()

        // 6. Navigate back to Tasks
        let tasksDockButton = app.buttons["tasksDockButton"]
        XCTAssertTrue(tasksDockButton.exists)
        tasksDockButton.tap()

        // 7. Verify we are back on the Task List View
        // By checking if the header text "Aujourd'hui" or the specific date string is there
        // We know TaskListView displays the current date
        let dateText = app.staticTexts[
            Date().formatted(date: .complete, time: .omitted).capitalized]
        XCTAssertTrue(
            dateText.waitForExistence(timeout: 2.0), "Should be back on the Task List view")
    }
}
