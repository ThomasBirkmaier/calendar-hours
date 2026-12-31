import XCTest

/// Takes the pictures of the iPhone for the App Store.
@MainActor
final class StorePictureTests: XCTestCase {
    private static let day = "2026-10-14"

    /// Goes from the line of the other calendars to the list, to a calendar and to its periods.
    func testLight() {
        let app = InventedApp(on: Self.day)
        XCTAssertTrue(app.shows(year: "2026"))
        keep("1-home-light")
        choose("label CONTAINS 'more calendar'")
        keep("2-list-light")
        choose("label BEGINSWITH 'Training, '")
        keep("3-training-week-light")
        app.tap(.hoursOfMonth)
        keep("4-training-month-light")
        app.tap(.hoursOfYear)
        keep("5-training-year-light")
        choose("label BEGINSWITH 'Training, '")
        keep("6-list-year-light")
        choose("label BEGINSWITH 'Work, '")
        keep("7-work-year-light")
        app.closeTitles()
        keep("8-closed-light")
        app.tap(.hoursOfMonth)
        keep("9-month-light")
    }

    /// Taps where the first button stands that such a condition holds for.
    private func choose(_ condition: String) {
        let button = XCUIApplication().buttons.matching(NSPredicate(format: condition)).firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        button.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    /// Shows the first view in the look that the device has.
    func testDark() {
        let app = InventedApp(on: Self.day)
        XCTAssertTrue(app.shows(year: "2026"))
        keep("6-home-dark")
    }

    /// Keeps a picture of the screen once everything has come to rest.
    private func keep(_ name: String) {
        XCTAssertFalse(XCUIApplication().buttons["never"].waitForExistence(timeout: 2))
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot(), quality: .original)
        picture.name = name
        picture.lifetime = .keepAlways
        add(picture)
    }

    deinit {
        // Nothing has to be given back.
    }
}
