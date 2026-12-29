import XCTest

extension StripTouchTests {
    /// A swipe above the strip goes on by the week, the month or the year under the finger, however
    /// fast it is.
    func testSwipeAboveTheStrip() {
        let app = InventedApp()
        app.go(.forward)
        XCTAssertTrue(app.frames("Week 3, 18 to 24 January"))
        app.go(.back)
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        app.go(.forward, over: .hoursOfMonth)
        XCTAssertTrue(app.frames("Week 5, 1 to 7 February"))
        app.go(.back, over: .hoursOfYear)
        XCTAssertTrue(app.shows(year: "2026"))
        // The finger came down on figures, and opened none of them.
        XCTAssertTrue(app.isClosed())
    }

    /// While a year is open, a swipe over the week still goes on by one week.
    func testSwipeOverTheWeekOfAnOpenYear() {
        let app = InventedApp()
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.frames("2027"))
        app.go(.forward)
        XCTAssertTrue(app.shows(week: "Week 3, 18 to 24 January"))
        XCTAssertTrue(app.frames("2027"))
    }
}
