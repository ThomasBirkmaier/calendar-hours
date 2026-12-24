import XCTest

/// What fingers do with the strip.
@MainActor
final class StripTouchTests: XCTestCase {
    /// So many flicks lead further than the readings know, and further than any year on show.
    private static let flicks = 12

    /// Many flicks in one direction find no end.
    func testManyFlicks() {
        let app = InventedApp()
        for _ in 1...Self.flicks { app.strip.swipeLeft(velocity: .fast) }
        XCTAssertNotEqual(app.year, "2027")
        for _ in 1...Self.flicks { app.strip.swipeRight(velocity: .fast) }
        app.press("Today")
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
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
        app.swipeAbove(from: 0.8, to: 0.2)
        XCTAssertTrue(app.frames("Week 3, 18 to 24 January"))
        app.swipeAbove(from: 0.2, to: 0.8)
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }

    deinit {
        // Nothing has to be given back.
    }
}
