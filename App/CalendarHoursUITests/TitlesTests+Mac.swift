import XCTest

/// How a calendar opens into its titles in a window as narrow as an iPhone.
@MainActor
final class TitlesTests: XCTestCase {
    /// A click on a calendar opens its titles, and a click on a title its events.
    func testCalendarOpensInANarrowWindow() {
        let app = InventedApp(on: "2026-10-14")
        let (wide, narrow) = (app.window.frame.width, 440.0)
        app.pullEdge(to: narrow)
        app.tap(.hoursOfMonth)
        // What speaks the calendars shares their line evenly, so "Training" stands elsewhere.
        let (line, middle, training) = ("Work, October", 0.5, 165.0)
        XCTAssertTrue(app.offers(line))
        app.app.buttons[line]
            .coordinate(withNormalizedOffset: CGVector(dx: 0, dy: middle))
            .withOffset(CGVector(dx: training, dy: 0))
            .choose()
        let title = "Strength, 6.25 hours"
        XCTAssertTrue(app.offers(title))
        app.app.buttons[title]
            .coordinate(withNormalizedOffset: CGVector(dx: middle, dy: middle))
            .choose()
        let words = "Thursday, 15 October: Strength from 18:30 to 19:45"
        let event = app.app.descendants(matching: .any)[words]
        XCTAssertTrue(event.waitForExistence(timeout: InventedApp.patience))
        // The next test finds the window as wide as it was.
        app.pullEdge(to: wide)
    }

    deinit {
        // Nothing has to be given back.
    }
}
