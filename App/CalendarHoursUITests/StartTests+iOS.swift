import XCTest

extension StartTests {
    /// A new start does not go on in the year that was framed.
    func testNewStartShowsTheWeek() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        XCTAssertTrue(app.frames("2027"))
        app.startAgain()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }

    /// Who comes back on the same day finds the hours of the year still open.
    func testComeBackSR09f5de7985f6AKz69y() {
        let app = InventedApp()
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.isOpen(.hoursOfYear))
        XCTAssertTrue(app.leaveAndComeBack())
        XCTAssertTrue(app.frames("2027"))
        XCTAssertTrue(app.isOpen(.hoursOfYear))
    }
}
