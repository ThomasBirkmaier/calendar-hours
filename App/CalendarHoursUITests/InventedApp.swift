import XCUIAutomation

/// The app with invented calendars around a day, and what it shows.
@MainActor
struct InventedApp {
    /// A way through time.
    enum Way {
        case back
        case forward
    }

    /// How long a slow simulator may take to show something.
    static let patience: TimeInterval = 30

    /// The app itself.
    let app = XCUIApplication()

    /// The area in which fingers move the weeks.
    var strip: XCUIElement { app.descendants(matching: .any)["strip"] }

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

    /// Returns whether the strip comes to frame the period with this name.
    func frames(_ name: String) -> Bool {
        strip.wait(for: \.valueText, toEqual: name, timeout: Self.patience)
    }

    /// Returns whether a button with this name comes to be there.
    func offers(_ name: String) -> Bool {
        app.buttons[name].waitForExistence(timeout: Self.patience)
    }

    /// Presses a button.
    func press(_ name: String) { app.buttons[name].tap() }

    /// Presses the button with this value among those that share a name, such as one in each row.
    func press(_ name: String, of value: String) {
        app.buttons.matching(identifier: name)
            .allElementsBoundByIndex
            .first { $0.valueText == value }?
            .tap()
    }

    /// Swipes across above the strip, which leads to the next week, month or year on the way.
    func go(_ way: Way) {
        let (left, right, height) = (0.2, 0.8, 0.2)
        let (start, end) = way == .back ? (left, right) : (right, left)
        let first = app.coordinate(withNormalizedOffset: CGVector(dx: start, dy: height))
        let last = app.coordinate(withNormalizedOffset: CGVector(dx: end, dy: height))
        first.press(forDuration: 0, thenDragTo: last, withVelocity: .fast, thenHoldForDuration: 0)
    }

    /// Ends the app as a person does in the list of the apps, and starts it again.
    func startAgain() {
        app.terminate()
        app.launch()
    }
}
