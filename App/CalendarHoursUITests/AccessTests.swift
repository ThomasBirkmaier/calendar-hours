import XCTest

/// What stands on the screen without the calendar access.
@MainActor
final class AccessTests: XCTestCase {
    /// Nothing but the cause is there, neither for the finger nor for VoiceOver.
    func testNoWeeksWithoutAccess() {
        for access in ["undecided", "denied"] {
            let invented = InventedApp(access: access)
            let cause = invented.app.staticTexts["access"]
            XCTAssertTrue(cause.waitForExistence(timeout: InventedApp.patience))
            XCTAssertFalse(invented.strip.exists)
            XCTAssertEqual(invented.app.staticTexts.count, 1)
            XCTAssertEqual(invented.app.buttons.count, 0)
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
