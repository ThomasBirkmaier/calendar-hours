import XCTest

/// Tells how the system names the strip, and what makes a window narrow.
@MainActor
final class DiagnosisTests: XCTestCase {
    /// Starts wide, so that the system keeps this state.
    func testA1Wide() {
        XCTAssertGreaterThan(widthToTell(InventedApp.wide), 0)
    }

    /// Tells how wide a window is that starts with an option for its place after a wide one.
    func testA2Narrow() {
        XCTAssertGreaterThan(widthToTell(InventedApp.narrow), 0)
    }

    /// Starts wide again.
    func testA3Wide() {
        XCTAssertGreaterThan(widthToTell(InventedApp.wide), 0)
    }

    /// Tells the same when the system has to forget the state of the window.
    func testA4Narrow() {
        let options = InventedApp.narrow + ["-ApplePersistenceIgnoreState", "YES"]
        XCTAssertGreaterThan(widthToTell(options), 0)
    }

    /// Starts wide after a narrow one, and forgets the state too.
    func testA5Wide() {
        let options = InventedApp.wide + ["-ApplePersistenceIgnoreState", "YES"]
        XCTAssertGreaterThan(widthToTell(options), 0)
    }

    /// Tells what stands in the elements.
    func testProbes() {
        let app = InventedApp()
        XCTAssertTrue(app.strip.waitForExistence(timeout: InventedApp.patience))
        for name in ["plain", "adjustable", "escapable", "text", "updating"] {
            let probe = app.app.descendants(matching: .any)["probe \(name)"]
            let type = probe.elementType.rawValue
            tell("\(name) \(type): \(String(describing: probe.value)) label \(probe.label)")
        }
    }

    private func widthToTell(_ options: [String]) -> Double {
        let app = XCUIApplication()
        app.launchArguments = ["-invented", "2027-01-13", "-AppleLocale", "en_GB"] + options
        app.launch()
        tell("frame \(app.windows.firstMatch.frame) with \(app.launchArguments)")
        return app.windows.firstMatch.frame.width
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
