import XCTest

extension StartTests {
    /// A new start does not go on in the year that was open.
    func testNewStartSR09f5de7985f6AKbwtz() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        XCTAssertTrue(app.frames("2027"))
        app.startAgain()
        XCTAssertTrue(app.frames("This week, 11 – 17 Jan"))
    }

    /// Who comes back on the same day goes on in the year that was open.
    func testComeBackSR09f5de7985f6AKz69y() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        XCTAssertTrue(app.frames("2027"))
        app.leaveAndComeBack()
        XCTAssertTrue(app.frames("2027"))
    }
}
