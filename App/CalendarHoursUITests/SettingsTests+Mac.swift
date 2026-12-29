import XCTest

extension SettingsTests {
    private static let work = "Work is in Office"
    private static let vacation = "Days off are in Vacation"
    private static let choice = "Training, 4 hours a week"

    /// The gear opens the settings in the window with the figures, and closes them again.
    func testGearOpensTheSettingsInTheWindow() {
        let app = InventedApp()
        app.press("settings")
        XCTAssertTrue(app.offers(Self.work))
        XCTAssertEqual(app.app.windows.count, 1)
        XCTAssertTrue(app.hasEachFigureOnce)
        app.press("settings")
        XCTAssertTrue(app.app.buttons[Self.work].waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isClosed())
    }

    /// The key for one step back closes the question and then the settings, and what was open
    /// before them is open again.
    func testEscapeGoesBackStepByStep() {
        let app = InventedApp()
        app.tap(.hoursOfMonth)
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
        app.openSettings()
        XCTAssertTrue(app.offers(Self.work))
        app.press(Self.work)
        XCTAssertTrue(app.offers(Self.choice))
        app.app.typeKey(.escape, modifierFlags: [])
        XCTAssertTrue(
            app.app.buttons[Self.choice].waitForNonExistence(timeout: InventedApp.patience)
        )
        XCTAssertTrue(app.app.buttons[Self.work].exists)
        app.app.typeKey(.escape, modifierFlags: [])
        XCTAssertTrue(app.app.buttons[Self.work].waitForNonExistence(timeout: InventedApp.patience))
        XCTAssertTrue(app.isOpen(.hoursOfMonth))
    }

    /// A click on a figure asks for what it is set by.
    func testFigureOpensItsQuestion() {
        let app = InventedApp()
        app.openSettings()
        XCTAssertTrue(app.offers(Self.work))
        app.tap(.hoursOfYear)
        XCTAssertTrue(app.offers(Self.choice))
        app.tap(.hoursOfYear)
        XCTAssertTrue(
            app.app.buttons[Self.choice].waitForNonExistence(timeout: InventedApp.patience)
        )
    }

    /// Tab goes from one word of the sentences to the next, and the space bar opens its question.
    func testTabGoesFromWordToWord() {
        XCTAssertTrue(InventedApp.isKeyboardNavigationOn, "System Settings must turn it on.")
        let app = InventedApp()
        app.openSettings()
        XCTAssertTrue(app.offers(Self.work))
        app.app.typeKey(.tab, modifierFlags: [])
        app.app.typeKey(.space, modifierFlags: [])
        let word = app.app.buttons[Self.vacation]
        XCTAssertTrue(
            word.wait(for: \.valueText, toEqual: "Open", timeout: InventedApp.patience)
        )
        XCTAssertEqual(app.app.buttons[Self.work].valueText, "Closed")
    }
}
