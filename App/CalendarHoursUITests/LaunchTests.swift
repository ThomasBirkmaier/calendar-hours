import XCTest

final class LaunchTests: XCTestCase {
    /// How long a slow simulator may take to show the first view.
    private static let patience: TimeInterval = 30

    @MainActor
    func testTheAppShowsItsNameAfterTheStart() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["Calendar Hours"].waitForExistence(timeout: Self.patience))
    }

    deinit {
        // Nothing has to be given back.
    }
}
