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

    /// Tab goes from the weeks to the days on site of the week and on to the hours of the month.
    func testHoursOfTheMonthByKeysSR9537f7d274bbAKh5z7() {
        XCTAssertTrue(InventedApp.isKeyboardNavigationOn, "System Settings must turn it on.")
        let app = InventedApp()
        XCTAssertTrue(app.isClosed())
        app.app.typeKey(.tab, modifierFlags: [])
        app.app.typeKey(.tab, modifierFlags: [])
        app.app.typeKey(.space, modifierFlags: [])
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
    }
}
