import XCTest

/// How a calendar and the work open into their titles, and a title into its events.
///
/// A Mac hides the names of these buttons from tests, because VoiceOver speaks others there.
@MainActor
final class TitlesTests: XCTestCase {
    /// A calendar opens in a month, a title of it opens, and one tap closes all of it.
    func testCalendarOpensIntoTitlesAndEvents() {
        let app = InventedApp(on: "2026-10-14")
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.openTitles(of: "Training", in: "October"))
        let title = "Strength, 6.25 hours"
        XCTAssertTrue(app.offers(title))
        let words = "Thursday, 15 October: Strength from 18:30 to 19:45"
        let event = app.app.descendants(matching: .any)[words]
        XCTAssertFalse(event.exists)
        app.press(title)
        XCTAssertTrue(event.waitForExistence(timeout: InventedApp.patience))
        app.press(title)
        XCTAssertTrue(event.waitForNonExistence(timeout: InventedApp.patience))
        app.closeTitles()
        XCTAssertTrue(app.app.buttons[title].waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isClosed())
        XCTAssertTrue(app.frames("This week, 12 to 18 October"))
    }

    /// The titles of a calendar stay open from the month to the year and back to the week.
    func testCalendarStaysOpenInAnotherPeriod() {
        let app = InventedApp(on: "2026-10-14")
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.openTitles(of: "Training", in: "October"))
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.offers("Swimming, 42 hours"))
        XCTAssertTrue(app.frames("2026"))
        app.tap(.hoursOfWeek)
        XCTAssertTrue(app.frames("This week, 12 to 18 October"))
        XCTAssertTrue(app.offers("Close the titles"))
    }

    /// A title with more events than have room goes to the top of the list.
    func testListGoesToTheTitleThatOpens() {
        let app = InventedApp(on: "2026-10-14")
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.openTitles(of: "Training", in: "2026"))
        XCTAssertTrue(app.offers("Swimming, 42 hours"))
        let title = app.app.buttons["Swimming, 42 hours"]
        let longest = app.app.buttons["Cycling, 72.5 hours"]
        let first = longest.top
        title.choose()
        XCTAssertTrue(title.comes(to: first))
        // Once it closes, the list is back at its beginning.
        title.choose()
        XCTAssertTrue(longest.comes(to: first))
        XCTAssertGreaterThan(title.top, first)
    }

    /// A title far below the many events of another one is in sight once it has opened or closed.
    func testTitleBelowALongOneOpensInSight() {
        let app = InventedApp(on: "2026-10-14")
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.openTitles(of: "Work", in: "October"))
        XCTAssertTrue(app.offers("Focus, 69 hours"))
        app.press("Focus, 69 hours")
        let title = app.app.buttons["Review, 1.5 hours"]
        XCTAssertTrue(title.waitForExistence(timeout: InventedApp.patience))
        title.choose()
        XCTAssertTrue(title.wait(for: \.valueText, toEqual: "Open", timeout: InventedApp.patience))
        let events = app.app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", ": Review from"))
        XCTAssertTrue(events.firstMatch.waitForExistence(timeout: InventedApp.patience))
        XCTAssertTrue(title.isHittable)
        XCTAssertTrue(events.firstMatch.isHittable)
        // It stays in sight when it closes.
        title.choose()
        XCTAssertTrue(events.firstMatch.waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(title.isHittable)
    }

    /// The list opens the titles of the work, and another month closes the open one.
    func testWorkOpensIntoItsTitles() {
        let app = InventedApp(on: "2026-10-14")
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.openTitles(of: "Work", in: "October"))
        XCTAssertTrue(app.offers("Focus, 69 hours"))
        app.press("Focus, 69 hours")
        let title = app.app.buttons["Focus, 69 hours"]
        XCTAssertTrue(title.wait(for: \.valueText, toEqual: "Open", timeout: InventedApp.patience))
        app.go(.back, over: .hoursOfMonth)
        XCTAssertTrue(app.frames("September"))
        XCTAssertTrue(title.waitForNonExistence(timeout: InventedApp.patience))
        app.go(.forward, over: .hoursOfMonth)
        XCTAssertTrue(app.offers("Focus, 69 hours"))
        XCTAssertEqual(title.valueText, "Closed")
        app.closeTitles()
        XCTAssertTrue(title.waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isClosed())
    }

    deinit {
        // Nothing has to be given back.
    }
}
