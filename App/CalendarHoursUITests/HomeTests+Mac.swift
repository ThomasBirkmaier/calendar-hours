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

    /// Tab goes row by row through a page, from the weeks at its foot on to the first row.
    func testHoursOfTheMonthByKeysSR9537f7d274bbAKh5z7() {
        XCTAssertTrue(InventedApp.isKeyboardNavigationOn, "System Settings must turn it on.")
        let app = InventedApp()
        let page = 960.0
        app.pullEdge(to: page)
        XCTAssertTrue(app.isClosed())
        let calendars = ["Training", "Study", "Errands", "Choir", "Family"]
        for _ in ["days on site of the week", "days"] + calendars + ["hours of the month"] {
            app.app.typeKey(.tab, modifierFlags: [])
        }
        app.app.typeKey(.space, modifierFlags: [])
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
    }
}
