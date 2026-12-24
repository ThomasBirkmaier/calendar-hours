import XCTest

extension StartTests {
    /// A new start does not go on in the year that was open.
    func testNewStartShowsTheWeek() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        XCTAssertTrue(app.frames("2027"))
        app.startAgain()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }

    /// Who comes back on the same day goes on in the year that was open.
    func testComeBackKeepsTheYear() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        XCTAssertTrue(app.frames("2027"))
        app.leaveAndComeBack()
        XCTAssertTrue(app.frames("2027"))
    }
}
