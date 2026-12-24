import XCTest

/// How a finger above the strip leads through weeks, months and years.
@MainActor
final class SelectPeriodTests: XCTestCase {
    /// One week back.
    func testWeekBackSR52ce13288a6aAKyrs6() {
        let app = InventedApp()
        app.go(.back)
        XCTAssertTrue(app.frames("Week 1, 4 to 10 January"))
        XCTAssertTrue(app.shows(week: "Week 1, 4 to 10 January"))
    }

    /// One week forward, into another year.
    func testWeekForwardSR52ce13288a6aAKcmkw() {
        let app = InventedApp()
        app.go(.back)
        app.go(.back)
        XCTAssertTrue(app.shows(week: "Week 53, 28 December to 3 January"))
        app.go(.forward)
        XCTAssertTrue(app.shows(week: "Week 1, 4 to 10 January"))
        XCTAssertTrue(app.shows(year: "2027"))
    }

    deinit {
        // Nothing has to be given back.
    }
}
