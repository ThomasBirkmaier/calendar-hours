import XCTest

/// What the words of the settings open and change.
@MainActor
final class SettingsTests: XCTestCase {
    /// A step changes the target at once, and the figures have it when the settings close.
    func testTargetChangesTheFigures() throws {
        let app = InventedApp()
        app.press("settings")
        XCTAssertTrue(app.offers("36 hours a week since October 2026"))
        app.press("36 hours a week since October 2026")
        XCTAssertTrue(app.offers("More"))
        try XCTUnwrap(app.button("More", of: "36 hours a week from October 2026")).tap()
        XCTAssertTrue(app.offers("36.1 hours a week since October 2026"))
        app.press("settings")
        let sentence = "This week, 11 to 17 January: actual 37.5 hours, target 36.1 hours"
        XCTAssertTrue(app.says(sentence, for: .hoursOfWeek))
        XCTAssertFalse(app.app.buttons["36.1 hours a week since October 2026"].exists)
    }

    /// A choice is selected by a tap, and its word says so.
    func testSecondWorkCalendarCounts() {
        let app = InventedApp()
        app.press("settings")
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
        app.press("settings")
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

    /// All settings are deleted after a question, and then the screen asks for the work calendar.
    func testDeletionAsksForTheWorkCalendar() {
        let app = InventedApp()
        app.press("settings")
        XCTAssertTrue(app.offers("Delete all settings"))
        app.press("Delete all settings")
        XCTAssertTrue(app.offers("Delete"))
        app.press("Delete")
        let question = app.app.descendants(matching: .any)["Which calendar is for work?"]
        XCTAssertTrue(question.waitForExistence(timeout: InventedApp.patience))
        XCTAssertFalse(app.app.buttons["Work is in Office"].exists)
    }

    deinit {
        // Nothing has to be given back.
    }
}
