import XCTest

extension StartTests {
    /// At the first start, “Start” has the place of the gear and asks which holidays are off
    /// before it closes the settings.
    func testStartStandsInThePlaceOfTheGear() {
        let app = InventedApp(options: ["-settings", "empty"])
        let (start, gear) = (app.app.buttons["start"], app.app.buttons["settings"])
        XCTAssertTrue(start.waitForExistence(timeout: InventedApp.patience))
        XCTAssertFalse(gear.exists)
        XCTAssertLessThanOrEqual(start.frame.maxX, app.app.buttons["rules"].frame.minX)
        start.choose()
        XCTAssertTrue(app.offers(anyNamed: "Epiphany"))
        start.choose()
        XCTAssertTrue(gear.waitForExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isClosed())
    }
}
