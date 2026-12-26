import XCTest

/// What the words of the settings open and change.
@MainActor
final class SettingsTests: XCTestCase {
    /// A step changes the target at once, and the figures have it when the settings close.
    func testTargetChangesTheFigures() throws {
        let app = InventedApp()
        app.openSettings()
        XCTAssertTrue(app.offers("36 hours a week since October 2026"))
        app.press("36 hours a week since October 2026")
        XCTAssertTrue(app.offers("More"))
        try XCTUnwrap(app.button("More", of: "36 hours a week from October 2026")).choose()
        XCTAssertTrue(app.offers("36.1 hours a week since October 2026"))
        app.closeSettings()
        let sentence = "This week, 11 to 17 January: actual 37.5 hours, target 36.1 hours"
        XCTAssertTrue(app.says(sentence, for: .hoursOfWeek))
        XCTAssertFalse(app.app.buttons["36.1 hours a week since October 2026"].exists)
    }

    /// A choice is selected by a tap or a click, and its word says so.
    func testSecondWorkCalendarCounts() {
        let app = InventedApp()
        app.openSettings()
        XCTAssertTrue(app.offers("Work is in Office"))
        app.press("Work is in Office")
        XCTAssertTrue(app.offers("Training, 4 hours a week"))
        app.press("Training, 4 hours a week")
        XCTAssertTrue(app.app.buttons["Training, 4 hours a week"].isSelected)
        XCTAssertTrue(app.offers("Work is in Office and Training"))
    }

    /// A calendar without its tick leaves the line and stays in the question.
    func testCalendarThatIsLeftOutCanComeBack() {
        let app = InventedApp()
        let training = "Training, 20.8 hours this year"
        app.openSettings()
        XCTAssertTrue(app.offers("All other calendars shown"))
        app.press("All other calendars shown")
        XCTAssertTrue(app.offers(training))
        XCTAssertTrue(app.app.buttons[training].isSelected)
        app.press(training)
        XCTAssertTrue(app.offers("4 of 5 other calendars shown"))
        XCTAssertFalse(app.app.buttons[training].isSelected)
        app.press(training)
        XCTAssertTrue(app.offers("All other calendars shown"))
        XCTAssertTrue(app.app.buttons[training].isSelected)
    }

    deinit {
        // Nothing has to be given back.
    }
}
