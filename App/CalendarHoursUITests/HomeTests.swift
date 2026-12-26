import XCTest

/// What a finger or a click opens above the strip.
@MainActor
final class HomeTests: XCTestCase {
    /// The sentences are the ones that the package of the views expects of the same calendars.
    func testFiguresAreSpokenOnceAndAsWholeSentences() {
        let app = InventedApp()
        let sentences: [InventedApp.Figure: String] = [
            .hoursOfWeek: "This week, 11 to 17 January: actual 37.5 hours, target 36 hours",
            .attendanceOfWeek: "This week, 11 to 17 January: 60 percent on site",
            .hoursOfMonth:
                "January: actual 131 hours, target 129.6 hours, target up to today 50.4 hours",
            .attendanceOfMonth: "January: 62 percent on site",
            .hoursOfYear:
                "2027: actual 166 hours, target 1,792.8 hours, target up to today 50.4 hours",
            .attendanceOfYear: "2027: 71 percent on site",
        ]
        for (figure, sentence) in sentences { XCTAssertTrue(app.says(sentence, for: figure)) }
        XCTAssertTrue(app.hasEachFigureOnce)
    }

    /// A tap or a click opens a month, and a second one closes it.
    func testMonthOpensAndCloses() {
        let app = InventedApp()
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
        XCTAssertTrue(app.frames("January"))
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.isClosed())
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }

    deinit {
        // Nothing has to be given back.
    }
}
