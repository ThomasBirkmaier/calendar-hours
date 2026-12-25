import XCTest

/// What fingers do with the strip.
@MainActor
final class StripTouchTests: XCTestCase {
    /// So many flicks lead further than the readings know, and further than any year on show.
    private static let flicks = 12

    /// Many flicks in one direction find no end.
    func testManyFlicks() {
        let app = InventedApp()
        let ways = [
            { app.strip.swipeLeft(velocity: .fast) }, { app.strip.swipeRight(velocity: .fast) },
        ]
        for flick in ways {
            for _ in 1...Self.flicks { flick() }
            // The figures of a year that has not been read yet come a moment later.
            let year = app.figure(.hoursOfYear)
            XCTAssertTrue(year.waitForExistence(timeout: InventedApp.patience))
            XCTAssertNotEqual(year.periodText, "2027")
            app.press("today")
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        }
    }

    /// A tap goes to the week under the finger.
    func testTapOnAWeek() {
        let app = InventedApp()
        let middle = app.strip.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        middle.withOffset(CGVector(dx: 56, dy: 0)).tap()
        XCTAssertTrue(app.frames("Week 3, 18 to 24 January"))
    }

    /// A swipe above the strip goes on by one week, however fast it is.
    func testSwipeAboveTheStrip() {
        let app = InventedApp()
        app.go(.forward)
        XCTAssertTrue(app.frames("Week 3, 18 to 24 January"))
        app.go(.back)
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        // The finger came down on figures, and opened none of them.
        XCTAssertTrue(app.isClosed())
    }

    deinit {
        // Nothing has to be given back.
    }
}
