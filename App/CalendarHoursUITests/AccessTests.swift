import XCTest

/// What stands on the screen without the calendar access.
@MainActor
final class AccessTests: XCTestCase {
    /// Nothing but the cause and its button is there, neither for the finger nor for VoiceOver.
    func testNoWeeksWithoutAccess() {
        for access in ["undecided", "denied"] {
            let invented = InventedApp(access: access)
            let button = invented.app.buttons["access"]
            XCTAssertTrue(button.waitForExistence(timeout: InventedApp.patience))
            XCTAssertFalse(invented.strip.exists)
            XCTAssertFalse(invented.figure(.hoursOfWeek).exists)
            XCTAssertEqual(invented.app.staticTexts.count, 2)
            XCTAssertEqual(invented.app.buttons.count, 1)
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
