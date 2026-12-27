import XCUIAutomation

/// The app with invented calendars around a day, and what it shows.
@MainActor
struct InventedApp {
    /// A way through time.
    enum Way {
        case back
        case forward
    }

    /// The app itself.
    let app = XCUIApplication()

    /// The area in which fingers move the weeks.
    var strip: XCUIElement { app.descendants(matching: .any)["strip"] }

    /// Starts the app in the United Kingdom on Wednesday, 13 January 2027.
    init() {
        self.init(options: [])
    }

    /// Starts the app there and on this day with further options, such as `-access` and `denied`.
    init(options: [String]) {
        self.init(on: "2027-01-13", region: "en_GB", options: Self.wide + options)
    }

    /// Starts the app in the United Kingdom on a day such as `2027-01-13`.
    init(on day: String) {
        self.init(on: day, region: "en_GB")
    }

    /// Starts the app on a day, with the language and the region of a device such as `en_US`.
    init(on day: String, region: String) {
        self.init(on: day, region: region, options: Self.wide)
    }

    /// Starts the app on a day in a window as narrow as an iPhone, where the titles of a calendar
    /// open as well.
    init(narrowOn day: String) {
        self.init(on: day, region: "en_GB", options: Self.narrow)
    }

    private init(on day: String, region: String, options: [String]) {
        app.launchArguments = ["-invented", day, "-AppleLocale", region] + options
        app.launch()
    }

    /// Returns whether the strip comes to frame the period with this name.
    func frames(_ name: String) -> Bool {
        strip.wait(for: \.periodOnShow, toEqual: name, timeout: Self.patience)
    }

    /// Returns whether a button with this name comes to be there.
    func offers(_ name: String) -> Bool {
        app.buttons[name].waitForExistence(timeout: Self.patience)
    }

    /// Presses a button.
    func press(_ name: String) { app.buttons[name].choose() }

    /// Returns the button with this value among those that share a name, such as one in each row.
    func button(_ name: String, of value: String) -> XCUIElement? {
        app.buttons.matching(identifier: name)
            .allElementsBoundByIndex
            .first { $0.valueText == value }
    }

    /// Flicks the strip, which lets it run over many weeks.
    func flick(_ way: Way) {
        let middle = 0.5
        flick(way, in: strip, at: middle)
    }

    /// Flicks across an element, at a part of its height.
    func flick(_ way: Way, in element: XCUIElement, at height: Double) {
        let (left, right) = (0.2, 0.8)
        let (start, end) = way == .back ? (left, right) : (right, left)
        element.coordinate(withNormalizedOffset: CGVector(dx: start, dy: height))
            .flick(to: element.coordinate(withNormalizedOffset: CGVector(dx: end, dy: height)))
    }

    /// Ends the app as a person does in the list of the apps, and starts it again.
    func startAgain() {
        app.terminate()
        app.launch()
    }
}
