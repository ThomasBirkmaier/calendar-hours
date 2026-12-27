import XCTest

/// Tells how the system names the strip, and what makes a window narrow.
@MainActor
final class DiagnosisTests: XCTestCase {
    /// Starts wide, so that the system keeps this state.
    func testA1Wide() {
        XCTAssertEqual(follow(InventedApp.wide), 0)
    }

    /// Tells how wide a window stays that starts narrow after a wide one.
    func testA2Narrow() {
        XCTAssertEqual(follow(InventedApp.narrow), 0)
    }

    /// Starts wide again.
    func testA3Wide() {
        XCTAssertEqual(follow(InventedApp.wide), 0)
    }

    /// Tells the same when the system has to forget the state of the window.
    func testA4Narrow() {
        let options = InventedApp.narrow + ["-ApplePersistenceIgnoreState", "YES"]
        XCTAssertEqual(follow(options), 0)
    }

    /// Tells what the strip says.
    func testStrip() {
        let app = InventedApp()
        XCTAssertTrue(app.strip.waitForExistence(timeout: InventedApp.patience))
        tell("\(app.strip.elementType.rawValue): \(String(describing: app.strip.value))")
    }

    /// Tells how wide the window is at once, later and after a click on the month.
    private func follow(_ options: [String]) -> Int {
        let app = XCUIApplication()
        app.launchArguments = ["-invented", "2026-10-14", "-AppleLocale", "en_GB"] + options
        app.launch()
        let window = app.windows["main"]
        tell("at once \(window.frame), windows \(app.windows.count)")
        let never = app.buttons["never"]
        XCTAssertFalse(never.waitForExistence(timeout: 4))
        tell("later \(window.frame)")
        let place = CGVector(dx: 0.5, dy: 0.5)
        app.descendants(matching: .any)["hours of the month"]
            .coordinate(withNormalizedOffset: place)
            .click()
        tell("clicked \(window.frame)")
        XCTAssertFalse(never.waitForExistence(timeout: 3))
        tell("after that \(window.frame)")
        return 0
    }

    private func tell(_ words: String) {
        let line = words.replacingOccurrences(of: "\n", with: " | ")
        for start in stride(from: 0, to: line.count, by: 300) {
            XCTFail("\(start): \(line.dropFirst(start).prefix(300))")
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
