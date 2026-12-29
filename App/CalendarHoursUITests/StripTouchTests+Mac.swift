import XCTest

extension StripTouchTests {
    /// Two fingers on the trackpad or on a mouse move the weeks from everywhere in the window, and
    /// up and down they do not.
    func testTwoFingersMoveTheStrip() {
        let app = InventedApp()
        let (little, much, middle) = (8.0, 200.0, 0.5)
        // The elements only speak, and what lies below them is meant.
        let spot = CGVector(dx: middle, dy: middle)
        for element in [app.strip, app.figure(.hoursOfWeek)] {
            let place = element.coordinate(withNormalizedOffset: spot)
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
            place.scroll(byDeltaX: little, deltaY: much)
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
            place.scroll(byDeltaX: -much, deltaY: little)
            XCTAssertTrue(app.offers("today"))
            app.press("today")
        }
    }
}
