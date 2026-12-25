import XCTest

/// What a finger opens above the strip.
@MainActor
final class HomeTests: XCTestCase {
    /// The sentences are the ones that the package of the views expects of the same calendars.
    func testFiguresAreSpokenOnceAndAsWholeSentences() {
        let app = InventedApp()
        let sentences: [InventedApp.Figure: String] = [
            .hoursOfWeek: "This week, 11 to 17 January: actual 41.3 hours, target 40 hours",
            .attendanceOfWeek: "This week, 11 to 17 January: 60 percent on site",
            .hoursOfMonth:
                "January: actual 82.5 hours, target 120 hours, target up to today 64 hours",
            .attendanceOfMonth: "January: 75 percent on site, 1 more day on site needed",
            .hoursOfYear:
                "2027: actual 82.5 hours, target 2,040 hours, target up to today 64 hours",
            .attendanceOfYear: "2027: 75 percent on site",
        ]
        for (figure, sentence) in sentences { XCTAssertTrue(app.says(sentence, for: figure)) }
        XCTAssertTrue(app.hasEachFigureOnce)
        XCTAssertFalse(app.app.staticTexts["On site"].exists)
    }

    /// A tap opens a month, and a second one closes it.
    func testMonthOpensAndCloses() {
        let app = InventedApp()
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
        XCTAssertTrue(app.frames("January"))
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.isClosed())
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }

    /// The rules close with a tap beside them, which opens nothing.
    func testRulesCloseWithATapAnywhere() {
        let app = InventedApp()
        let rules = app.app.descendants(matching: .any)["how it counts"]
        // The figures, a week beside the cursor and a button that has its own use otherwise.
        let (figures, week) = (CGVector(dx: 0.5, dy: 0.25), CGVector(dx: 0.8, dy: 0.7))
        let settings = app.app.buttons["settings"].frame
        let button = CGVector(dx: settings.midX, dy: settings.midY)
        let corner = app.app.coordinate(withNormalizedOffset: .zero)
        let places = [
            app.app.coordinate(withNormalizedOffset: figures),
            app.app.coordinate(withNormalizedOffset: week),
            corner.withOffset(button),
        ]
        for place in places {
            app.press("rules")
            XCTAssertTrue(rules.waitForExistence(timeout: InventedApp.patience))
            place.tap()
            XCTAssertTrue(rules.waitForNonExistence(timeout: InventedApp.patience))
            XCTAssertTrue(app.isClosed())
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
