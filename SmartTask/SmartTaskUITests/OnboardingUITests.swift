import XCTest

final class OnboardingUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testOnboardingFlow() throws {
        let app = XCUIApplication()
        // Reset state to simulate first launch
        app.launchArguments.append("--reset-onboarding")
        app.launch()

        // Check if OnboardingView is displayed
        XCTAssertTrue(app.staticTexts["Welcome to SmartTask"].exists)
        
        // Enter Name (Validation requirement)
        let nameField = app.textFields["Your Name"]
        XCTAssertTrue(nameField.exists)
        nameField.tap()
        nameField.typeText("Test User")
        
        // Next -> Location
        app.buttons["Next"].tap()
        XCTAssertTrue(app.staticTexts["Enable Context Awareness"].exists)
        
        // Next -> Define
        app.buttons["Next"].tap()
        XCTAssertTrue(app.staticTexts["Define Your Places"].exists)
        
        // Next -> Notification
        app.buttons["Next"].tap()
        XCTAssertTrue(app.staticTexts["Stay Updated"].exists)
        
        // Next -> Widget
        app.buttons["Next"].tap()
        XCTAssertTrue(app.staticTexts["Stay in Context"].exists)
        XCTAssertTrue(app.buttons["Get Started"].exists)
    }
}
