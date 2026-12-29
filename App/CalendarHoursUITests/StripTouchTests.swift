import XCTest

/// What a finger or a pointer does with the strip.
@MainActor
final class StripTouchTests: XCTestCase {
    /// So many flicks lead further than the readings know, and further than any year on show.
    private static let flicks = 12

    /// Many flicks in one direction find no end.
    func testManyFlicks() {
        let app = InventedApp()
        for way in [InventedApp.Way.forward, .back] {
            for _ in 1...Self.flicks { app.flick(way) }
            // The figures of a year that has not been read yet come a moment later.
            let year = app.figure(.hoursOfYear)
            XCTAssertTrue(year.waitForExistence(timeout: InventedApp.patience))
            XCTAssertNotEqual(year.periodText, "2027")
            app.press("today")
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        }
    }

    /// While a year is open, a flick of the strip goes on by one year.
    func testFlickToAnotherYear() {
        let app = InventedApp()
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.frames("2027"))
        app.flick(.forward)
        XCTAssertTrue(app.frames("2028"))
        app.flick(.back)
        XCTAssertTrue(app.frames("2027"))
        // The week of today is read again.
        XCTAssertTrue(app.shows(week: "This week, 11 to 17 January"))
    }

    /// A tap or a click goes to the week under it.
    func testTapOnAWeek() {
        let app = InventedApp()
        let middle = app.strip.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        middle.withOffset(CGVector(dx: 56, dy: 0)).choose()
        XCTAssertTrue(app.frames("Week 3, 18 to 24 January"))
    }

    deinit {
        // Nothing has to be given back.
    }
}
