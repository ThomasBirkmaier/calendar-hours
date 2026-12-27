import XCTest

/// How a calendar and the work open into their titles, and a title into its events.
@MainActor
final class TitlesTests: XCTestCase {
    /// A calendar opens in a month, a title of it opens, and each tap leads back again.
    func testCalendarOpensIntoTitlesAndEvents() {
        let app = InventedApp(narrowOn: "2026-10-14")
        XCTAssertEqual("\(app.app.windows.firstMatch.frame) \(app.app.launchArguments)", "")
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.offers("Training, 16.8"))
        app.press("Training, 16.8")
        let title = "Strength, 6.25 hours"
        XCTAssertTrue(app.offers(title))
        let words = "Thursday, 15 October: Strength from 18:30 to 19:45"
        let event = app.app.descendants(matching: .any)[words]
        XCTAssertFalse(event.exists)
        app.press(title)
        XCTAssertTrue(event.waitForExistence(timeout: InventedApp.patience))
        app.press(title)
        XCTAssertTrue(event.waitForNonExistence(timeout: InventedApp.patience))
        app.press("Training, 16.8")
        XCTAssertTrue(app.app.buttons[title].waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
    }

    /// A title with more events than have room goes to the top of the list.
    func testListGoesToTheTitleThatOpens() {
        let app = InventedApp(narrowOn: "2026-10-14")
        XCTAssertEqual("\(app.app.windows.firstMatch.frame) \(app.app.launchArguments)", "")
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.offers("Training, 179"))
        app.press("Training, 179")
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
        let app = InventedApp(narrowOn: "2026-10-14")
        XCTAssertEqual("\(app.app.windows.firstMatch.frame) \(app.app.launchArguments)", "")
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.offers("Work"))
        app.press("Work")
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

    /// "Work" opens the titles of the work, and another month closes the open one.
    func testWorkOpensIntoItsTitles() {
        let app = InventedApp(narrowOn: "2026-10-14")
        XCTAssertEqual("\(app.app.windows.firstMatch.frame) \(app.app.launchArguments)", "")
        XCTAssertFalse(app.app.buttons["Work"].exists)
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.offers("Work"))
        app.press("Work")
        XCTAssertTrue(app.offers("Focus, 69 hours"))
        app.press("Focus, 69 hours")
        let title = app.app.buttons["Focus, 69 hours"]
        XCTAssertTrue(title.wait(for: \.valueText, toEqual: "Open", timeout: InventedApp.patience))
        app.go(.back)
        XCTAssertTrue(app.frames("September"))
        XCTAssertTrue(title.waitForNonExistence(timeout: InventedApp.patience))
        app.go(.forward)
        XCTAssertTrue(app.offers("Focus, 69 hours"))
        XCTAssertEqual(title.valueText, "Closed")
        app.press("Work")
        XCTAssertTrue(title.waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
    }

    deinit {
        // Nothing has to be given back.
    }
}
