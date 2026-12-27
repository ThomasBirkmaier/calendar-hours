import XCTest

extension StartTests {
    /// At the first start, the question for the holidays stands beside the button of the rules and
    /// not below it.
    func testQuestionStandsBesideTheRules() {
        let app = InventedApp(options: ["-settings", "empty"])
        let question = app.app.buttons["Which holidays are off?"]
        XCTAssertTrue(question.waitForExistence(timeout: InventedApp.patience))
        XCTAssertLessThan(question.frame.maxX, app.app.buttons["rules"].frame.minX)
    }
}
