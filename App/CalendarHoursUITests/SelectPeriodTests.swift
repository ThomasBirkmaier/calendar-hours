import XCTest

/// How the buttons lead through weeks, months and years.
@MainActor
final class SelectPeriodTests: XCTestCase {
    /// One week back.
    func testWeekBackSR52ce13288a6aAKyrs6() {
        let app = InventedApp()
        app.press("Back")
        XCTAssertTrue(app.frames("Week 1, 4 to 10 January"))
        XCTAssertTrue(app.shows(dates: "4 – 10 Jan"))
    }

    /// One week forward, into another year.
    func testWeekForwardSR52ce13288a6aAKcmkw() {
        let app = InventedApp()
        app.press("Back")
        app.press("Back")
        XCTAssertTrue(app.shows(dates: "28 Dec – 3 Jan"))
        app.press("Forward")
        XCTAssertTrue(app.shows(dates: "4 – 10 Jan"))
        XCTAssertTrue(app.shows(year: "2027"))
    }

    deinit {
        // Nothing has to be given back.
    }
}
