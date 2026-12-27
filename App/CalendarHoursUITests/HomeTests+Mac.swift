import XCTest

extension HomeTests {
    /// The rules open beside their button, and the key for one step back closes them.
    func testRulesCloseWithAKey() {
        let app = InventedApp()
        let rules = app.app.descendants(matching: .any)["how it counts"]
        app.press("rules")
        XCTAssertTrue(rules.waitForExistence(timeout: InventedApp.patience))
        app.app.typeKey(.escape, modifierFlags: [])
        XCTAssertTrue(rules.waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isClosed())
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }
}
