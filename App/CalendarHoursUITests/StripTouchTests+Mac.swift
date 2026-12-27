import XCTest

extension StripTouchTests {
    /// Two fingers on the trackpad or on a mouse move the weeks from everywhere in the window, and
    /// up and down they do not.
    func testTwoFingersMoveTheStrip() {
        let app = InventedApp()
        let (little, much) = (8.0, 200.0)
        for place in [app.strip, app.figure(.hoursOfWeek)] {
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
            place.scroll(byDeltaX: little, deltaY: much)
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
            place.scroll(byDeltaX: -much, deltaY: little)
            XCTAssertTrue(app.offers("today"))
            app.press("today")
        }
    }
}
