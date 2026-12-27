import XCTest

/// Takes the pictures of the iPhone for the App Store.
@MainActor
final class StorePictureTests: XCTestCase {
    private static let day = "2026-10-14"

    /// Goes through the views that the App Store shows, in the light.
    func testLight() {
        XCUIDevice.shared.appearance = .light
        let app = InventedApp(on: Self.day)
        XCTAssertTrue(app.shows(year: "2026"))
        keep("1-home-light")
        app.tap(.hoursOfWeek)
        XCTAssertTrue(app.isOpen(.hoursOfWeek))
        keep("2-week-light")
        app.tap(.hoursOfWeek)
        XCTAssertTrue(app.isClosed())
        app.tap(.attendanceOfWeek)
        XCTAssertTrue(app.isOpen(.attendanceOfWeek))
        keep("3-on-site-light")
        app.tap(.attendanceOfWeek)
        XCTAssertTrue(app.isClosed())
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.isOpen(.hoursOfYear))
        keep("4-year-light")
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.isClosed())
        app.openSettings()
        XCTAssertTrue(app.offers("Privacy policy") || app.app.links["Privacy policy"].exists)
        keep("5-settings-light")
    }

    /// Shows the first view in the dark.
    func testDark() {
        XCUIDevice.shared.appearance = .dark
        let app = InventedApp(on: Self.day)
        XCTAssertTrue(app.shows(year: "2026"))
        keep("6-home-dark")
        XCUIDevice.shared.appearance = .light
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
