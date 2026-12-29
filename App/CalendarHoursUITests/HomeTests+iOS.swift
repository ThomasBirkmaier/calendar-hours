import XCTest

extension HomeTests {
    /// Parts of the width and of the height of the screen.
    private enum Part {
        static let middle = 0.5
        static let right = 0.8
        static let figures = 0.25
        static let weeks = 0.7
    }

    /// The smallest size of text and the first two above the default leave the picture its room.
    func testALargerTextKeepsTheStrip() {
        for step in ["XS", "XL", "XXL"] {
            let size = "UICTContentSizeCategory\(step)"
            let app = InventedApp(options: ["-UIPreferredContentSizeCategoryName", size])
            XCTAssertTrue(app.frames("This week, 11 to 17 January"), step)
        }
    }

    /// The rules close with a tap beside them, which opens nothing.
    func testRulesCloseWithATapAnywhere() {
        let app = InventedApp()
        let rules = app.app.descendants(matching: .any)["how it counts"]
        // The figures, a week beside the cursor and a button that has its own use otherwise.
        let (figures, week) = (
            CGVector(dx: Part.middle, dy: Part.figures), CGVector(dx: Part.right, dy: Part.weeks),
        )
        let settings = app.app.buttons["settings"].frame
        let button = CGVector(dx: settings.midX, dy: settings.midY)
        let corner = app.app.coordinate(withNormalizedOffset: .zero)
        let places = [
            app.app.coordinate(withNormalizedOffset: figures),
            app.app.coordinate(withNormalizedOffset: week),
            corner.withOffset(button),
        ]
        for place in places {
            app.press("rules")
            XCTAssertTrue(rules.waitForExistence(timeout: InventedApp.patience))
            place.choose()
            XCTAssertTrue(rules.waitForNonExistence(timeout: InventedApp.patience))
            XCTAssertTrue(app.isClosed())
            XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        }
    }
}
