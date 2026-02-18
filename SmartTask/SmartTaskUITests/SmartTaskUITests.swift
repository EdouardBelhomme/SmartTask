//
//  SmartTaskUITests.swift
//  SmartTaskUITests
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import XCTest

@MainActor
final class SmartTaskUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAppLaunch() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertEqual(app.state, .runningForeground)
    }
}
