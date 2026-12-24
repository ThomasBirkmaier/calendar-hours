import XCUIAutomation

/// The app with invented calendars around a day, and what it shows.
@MainActor
struct InventedApp {
    /// How long a slow simulator may take to show something.
    static let patience: TimeInterval = 30

    /// The app itself.
    let app = XCUIApplication()

    /// The area in which fingers move the weeks.
    var strip: XCUIElement { app.descendants(matching: .any)["strip"] }

    /// The year on the screen.
    var year: String { app.staticTexts["year"].label }

    /// Starts the app in the United Kingdom on Wednesday, 13 January 2027.
    init() {
        self.init(on: "2027-01-13")
    }

    /// Starts the app in the United Kingdom on a day such as `2027-01-13`.
    init(on day: String) {
        self.init(on: day, region: "en_GB")
    }

    /// Starts the app.
    ///
    /// - Parameters:
    ///   - day: The day of today, such as `2027-01-13`.
    ///   - region: The language and the region of the device.
    init(on day: String, region: String) {
        app.launchArguments = ["-invented", day, "-AppleLocale", region]
        app.launch()
    }

    /// Starts the app in the United Kingdom without the calendar access.
    init(access: String) {
        app.launchArguments = [
            "-invented", "2027-01-13", "-access", access, "-AppleLocale", "en_GB",
        ]
        app.launch()
    }

    /// Returns whether the screen comes to name the week with these days.
    func shows(dates: String) -> Bool { text("dates", comesTo: dates) }

    /// Returns whether the screen comes to name this year.
    func shows(year: String) -> Bool { text("year", comesTo: year) }

    /// Returns whether the strip comes to frame the period with this name.
    func frames(_ name: String) -> Bool {
        strip.wait(for: \.valueText, toEqual: name, timeout: Self.patience)
    }

    /// Presses a button.
    func press(_ name: String) { app.buttons[name].tap() }

    /// Swipes sideways above the strip, between two parts of the width of the screen.
    func swipeAbove(from start: Double, to end: Double) {
        let height = 0.2
        let first = app.coordinate(withNormalizedOffset: CGVector(dx: start, dy: height))
        let last = app.coordinate(withNormalizedOffset: CGVector(dx: end, dy: height))
        first.press(forDuration: 0, thenDragTo: last, withVelocity: .fast, thenHoldForDuration: 0)
    }

    /// Ends the app as a person does in the list of the apps, and starts it again.
    func startAgain() {
        app.terminate()
        app.launch()
    }

    private func text(_ name: String, comesTo goal: String) -> Bool {
        app.staticTexts[name].wait(for: \.label, toEqual: goal, timeout: Self.patience)
    }
}
