import XCTest

/// What the words of the settings open and change.
@MainActor
final class SettingsTests: XCTestCase {
    /// A step changes the target at once, and the figures have it when the settings close.
    func testTargetChangesTheFigures() {
        let app = InventedApp()
        app.press("settings")
        XCTAssertTrue(app.offers("40 hours a week"))
        app.press("40 hours a week")
        XCTAssertTrue(app.offers("More"))
        app.press("More")
        XCTAssertTrue(app.offers("40.1 hours a week"))
        app.press("settings")
        let sentence = "This week, 11 to 17 January: actual 41.3 hours, target 40.1 hours"
        XCTAssertTrue(app.says(sentence, for: .hoursOfWeek))
        XCTAssertFalse(app.app.buttons["40.1 hours a week"].exists)
    }

    /// A choice is selected by a tap, and its word says so.
    func testSecondWorkCalendarCounts() {
        let app = InventedApp()
        app.press("settings")
        XCTAssertTrue(app.offers("Work is in Work"))
        app.press("Work is in Work")
        XCTAssertTrue(app.offers("Training, 3.5 hours a week"))
        app.press("Training, 3.5 hours a week")
        XCTAssertTrue(app.app.buttons["Training, 3.5 hours a week"].isSelected)
        XCTAssertTrue(app.offers("Work is in Training and Work"))
    }

    deinit {
        // Nothing has to be given back.
    }
}
