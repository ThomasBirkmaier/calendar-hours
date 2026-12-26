import XCTest

extension StripTouchTests {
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
}
