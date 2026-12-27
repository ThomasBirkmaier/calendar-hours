import XCTest

/// What stands on the screen without the calendar access.
@MainActor
final class AccessTests: XCTestCase {
    /// Only the cause and its button are there, neither figures nor weeks nor buttons for them.
    func testNoWeeksWithoutAccess() {
        for (access, answer) in [
            ("undecided", "Continue"), ("denied", InventedApp.systemSettings),
        ] {
            let invented = InventedApp(options: ["-access", access])
            let button = invented.app.buttons["access"]
            XCTAssertTrue(button.waitForExistence(timeout: InventedApp.patience))
            XCTAssertEqual(button.label, answer)
            let texts = invented.app.descendants(matching: .any)
            XCTAssertTrue(texts["No calendar access"].exists)
            XCTAssertFalse(invented.strip.exists)
            for figure in InventedApp.Figure.allCases {
                XCTAssertFalse(invented.figure(figure).exists)
            }
            for name in ["rules", "settings", "today"] {
                XCTAssertFalse(invented.app.buttons[name].exists)
            }
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
