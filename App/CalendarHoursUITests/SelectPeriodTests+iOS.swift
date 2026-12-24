import XCTest

extension SelectPeriodTests {
    /// One month back, into another year, frames the last week that starts there.
    func testMonthBackSR52ce13288a6aAKrzpkSR52ce13288a6aAKmn9k() {
        let app = InventedApp()
        app.pinch(.fromWeekToMonth)
        XCTAssertTrue(app.frames("January"))
        app.press("Back")
        XCTAssertTrue(app.frames("December"))
        XCTAssertTrue(app.shows(year: "2026"))
        XCTAssertTrue(app.shows(dates: "30 Nov – 6 Dec"))
    }

    /// One year forward frames the first week that starts there.
    func testYearForwardSR52ce13288a6aAKcryjSR52ce13288a6aAKc7v2() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        XCTAssertTrue(app.frames("2027"))
        app.press("Forward")
        XCTAssertTrue(app.frames("2028"))
        XCTAssertTrue(app.shows(dates: "3 – 9 Jan"))
    }

    /// Back to today from a week of another year.
    func testTodaySR52ce13288a6aAKsygp() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        app.press("Back")
        app.press("Back")
        XCTAssertTrue(app.frames("2025"))
        app.pinch(.fromYearToWeek)
        XCTAssertTrue(app.shows(year: "2025"))
        app.press("Today")
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        XCTAssertTrue(app.shows(year: "2027"))
    }
}
