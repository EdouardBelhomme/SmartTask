import XCTest

@MainActor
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
        XCTAssertTrue(app.staticTexts["welcomeTitle"].exists)

        // Enter Name (Validation requirement)
        let nameField = app.textFields["onboardingNameField"]
        XCTAssertTrue(nameField.exists)
        nameField.tap()
        nameField.typeText("Test User")

        // Next -> Location
        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["locationSetupTitle"].waitForExistence(timeout: 2.0))

        // Next -> Define
        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["locationDefTitle"].waitForExistence(timeout: 2.0))

        // Next -> Notification
        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["notificationsTitle"].waitForExistence(timeout: 2.0))

        // Next -> Widget
        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["widgetTutorialTitle"].waitForExistence(timeout: 2.0))
        XCTAssertTrue(app.buttons["onboardingNextButton"].exists)
    }
}
