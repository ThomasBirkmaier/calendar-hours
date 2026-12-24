import XCTest

/// What a finger opens above the strip.
@MainActor
final class HomeTests: XCTestCase {
    /// A tap opens a month, and a second one closes it.
    func testMonthOpensAndCloses() {
        let app = InventedApp()
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
        XCTAssertTrue(app.frames("January"))
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.isClosed())
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }

    /// The rules close with a tap beside them, which opens nothing.
    func testRulesCloseWithATapAnywhere() {
        let app = InventedApp()
        app.press("rules")
        let rules = app.app.descendants(matching: .any)["how it counts"]
        XCTAssertTrue(rules.waitForExistence(timeout: InventedApp.patience))
        app.app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25)).tap()
        XCTAssertTrue(rules.waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isClosed())
    }

    deinit {
        // Nothing has to be given back.
    }
}
