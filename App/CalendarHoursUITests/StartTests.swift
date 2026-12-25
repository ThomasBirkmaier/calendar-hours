import XCTest

/// What the app shows when it starts or comes back.
@MainActor
final class StartTests: XCTestCase {
    /// The start shows the week of today.
    func testStartSR09f5de7985f6AKwpxd() {
        let app = InventedApp()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        XCTAssertTrue(app.shows(week: "This week, 11 to 17 January"))
        XCTAssertTrue(app.shows(year: "2027"))
    }

    /// Sunday is the last day of the week.
    func testSundaySR09f5de7985f6AKbrhh() {
        let app = InventedApp(on: "2027-01-17")
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
    }

    /// A week starts on Monday in the United States as well.
    func testUnitedStatesSR09f5de7985f6AKfgdj() {
        let app = InventedApp(on: "2027-01-17", region: "en_US")
        XCTAssertTrue(app.frames("This week, January 11 to 17"))
    }

    /// A new start closes the hours of the year.
    func testNewStartSR09f5de7985f6AKbwtz() {
        let app = InventedApp()
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.isOpen(.hoursOfYear))
        app.startAgain()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        XCTAssertTrue(app.isClosed())
    }

    deinit {
        // Nothing has to be given back.
    }
}
