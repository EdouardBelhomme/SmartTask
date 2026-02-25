import XCTest

@MainActor
final class OnboardingUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testOnboardingFlow() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--reset-onboarding")
        app.launch()

        XCTAssertTrue(app.staticTexts["welcomeTitle"].exists)

        let nameField = app.textFields["onboardingNameField"]
        XCTAssertTrue(nameField.exists)
        nameField.tap()
        nameField.typeText("Test User")

        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["locationSetupTitle"].waitForExistence(timeout: 2.0))

        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["locationDefTitle"].waitForExistence(timeout: 2.0))

        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["notificationsTitle"].waitForExistence(timeout: 2.0))

        app.buttons["onboardingNextButton"].tap()
        XCTAssertTrue(app.staticTexts["widgetTutorialTitle"].waitForExistence(timeout: 2.0))
        XCTAssertTrue(app.buttons["onboardingNextButton"].exists)
    }
}
