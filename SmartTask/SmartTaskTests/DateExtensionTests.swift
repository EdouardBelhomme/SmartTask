//
//  DateExtensionTests.swift
//  SmartTaskTests
//
//  Created by SmartTask UI Tests.
//

import XCTest

@testable import SmartTask

final class DateExtensionTests: XCTestCase {

    var calendar: Calendar!

    override func setUpWithError() throws {
        calendar = Calendar.current
    }

    func testStartOfMonth() throws {
        // Given
        var components = DateComponents()
        components.year = 2026
        components.month = 2
        components.day = 15
        let midMonthDate = calendar.date(from: components)!

        // When
        let startOfMonth = midMonthDate.startOfMonth

        // Then
        let startComponents = calendar.dateComponents([.year, .month, .day], from: startOfMonth)
        XCTAssertEqual(startComponents.year, 2026)
        XCTAssertEqual(startComponents.month, 2)
        XCTAssertEqual(startComponents.day, 1)
    }

    func testEndOfMonth() throws {
        // Given
        var components = DateComponents()
        components.year = 2026
        components.month = 2
        components.day = 10
        let date = calendar.date(from: components)!

        // When
        let endOfMonth = date.endOfMonth

        // Then
        let endComponents = calendar.dateComponents([.year, .month, .day], from: endOfMonth)
        XCTAssertEqual(endComponents.year, 2026)
        XCTAssertEqual(endComponents.month, 2)
        XCTAssertEqual(endComponents.day, 28)
    }

    func testStartOfDay() throws {
        let now = Date()
        let startOfDay = now.startOfDay

        let components = calendar.dateComponents([.hour, .minute, .second], from: startOfDay)
        XCTAssertEqual(components.hour, 0)
        XCTAssertEqual(components.minute, 0)
        XCTAssertEqual(components.second, 0)
    }

    func testDaysInMonth() throws {
        // Given
        var components = DateComponents()
        components.year = 2026
        components.month = 4  // April has 30 days
        let aprilDate = calendar.date(from: components)!

        // When
        let days = aprilDate.daysInMonth()

        // Then
        XCTAssertEqual(days.count, 30)
    }

    func testIsSameDay() throws {
        var components = DateComponents()
        components.year = 2026
        components.month = 5
        components.day = 20
        components.hour = 10
        let date1 = calendar.date(from: components)!

        components.hour = 22
        let date2 = calendar.date(from: components)!

        components.day = 21
        let date3 = calendar.date(from: components)!

        XCTAssertTrue(date1.isSameDay(as: date2))
        XCTAssertFalse(date1.isSameDay(as: date3))
    }
}
