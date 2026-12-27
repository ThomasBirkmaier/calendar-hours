import XCTest

/// Tells how the system names the strip, and what makes a window narrow.
@MainActor
final class DiagnosisTests: XCTestCase {
    /// Tells what stands in the element of the strip.
    func testStrip() throws {
        let app = InventedApp()
        XCTAssertTrue(app.strip.waitForExistence(timeout: InventedApp.patience))
        tell("value \(String(describing: app.strip.value)) type \(app.strip.elementType.rawValue)")
        tell(app.strip.debugDescription)
        tell("\(try app.strip.snapshot().dictionaryRepresentation)")
        tell("count \(app.app.descendants(matching: .any).matching(identifier: "strip").count)")
    }

    /// Tells how wide a window is that starts with an option for its place.
    func testNarrowByOption() {
        XCTAssertGreaterThan(widthToTell(InventedApp.narrow), 0)
    }

    /// Tells the same when the system may keep the state of the window.
    func testNarrowWithState() {
        let options = InventedApp.narrow + ["-ApplePersistenceIgnoreState", "NO"]
        XCTAssertGreaterThan(widthToTell(options), 0)
    }

    /// Tells how wide a window is after a pull at its edge.
    func testNarrowByHand() {
        let app = InventedApp()
        let window = app.app.windows.firstMatch
        tell("before \(window.frame)")
        window.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 0.5))
            .withOffset(CGVector(dx: -1, dy: 0))
            .click(
                forDuration: 0.3,
                thenDragTo: window.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5))
                    .withOffset(CGVector(dx: 440, dy: 0)),
                withVelocity: .default,
                thenHoldForDuration: 0.3,
            )
        tell("after \(window.frame)")
        XCTAssertGreaterThan(window.frame.width, 0)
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
