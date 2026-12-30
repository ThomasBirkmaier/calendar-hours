import XCTest

extension SelectPeriodTests {
    /// One month back, into another year, frames the last week that starts there.
    func testMonthBackSR52ce13288a6aAKrzpkSR52ce13288a6aAKmn9k() {
        let app = InventedApp()
        app.pinch(.fromWeekToMonth)
        XCTAssertTrue(app.frames("January"))
        app.go(.back, over: .hoursOfMonth)
        XCTAssertTrue(app.frames("December"))
        XCTAssertTrue(app.shows(year: "2026"))
        XCTAssertTrue(app.shows(week: "Week 49, 30 November to 6 December"))
    }

    /// One year forward frames the first week that starts there.
    func testYearForwardSR52ce13288a6aAKcryjSR52ce13288a6aAKc7v2() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        XCTAssertTrue(app.frames("2027"))
        app.go(.forward, over: .hoursOfYear)
        XCTAssertTrue(app.frames("2028"))
        XCTAssertTrue(app.shows(week: "Week 1, 3 to 9 January"))
    }

    /// Back to today from a week of another year.
    func testTodaySR52ce13288a6aAKsygp() {
        let app = InventedApp()
        app.pinch(.fromWeekToYear)
        app.go(.back, over: .hoursOfYear)
        app.go(.back, over: .hoursOfYear)
        XCTAssertTrue(app.frames("2025"))
        app.pinch(.fromYearToWeek)
        XCTAssertTrue(app.shows(year: "2025"))
        app.press("today")
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        XCTAssertTrue(app.shows(year: "2027"))
    }

    /// A keyboard at an iPhone moves the weeks with its arrows.
    func testArrowKeySR9537f7d274bbAKy65d() {
        let app = InventedApp()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        app.app.typeKey(.rightArrow, modifierFlags: [])
        XCTAssertTrue(app.frames("Week 3, 18 to 24 January"))
    }
}
