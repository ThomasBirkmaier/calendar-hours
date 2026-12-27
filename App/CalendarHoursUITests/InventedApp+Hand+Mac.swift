import XCUIAutomation

extension InventedApp {
    /// How long a Mac may take to show something.
    static let patience: TimeInterval = 8
    /// The button that leads to the settings of the device.
    static let systemSettings = "Open System Settings"

    /// Starts with a wide window, wherever the last one was.
    ///
    /// The numbers are its left and lower edge, its size and the display that they were made for,
    /// which the system fits to the real one.
    static let wide = ["-NSWindow Frame main", "0 0 1120 720 0 0 1120 743 "]

    /// Returns whether a figure stands open for good, as the week does in the wide window of the
    /// first start.
    static func isAlwaysOpen(_ figure: Figure) -> Bool { figure == .hoursOfWeek }

    /// Returns how this week is spoken, which stands open and so tells the commute as well.
    static func week(target: String) -> String {
        let actual = "actual 37.5 hours, with the commute 42 hours"
        return "This week, 11 to 17 January: \(actual), target \(target)"
    }

    /// Goes to the next week, month or year on the way with the keys of the menu.
    func go(_ way: Way) {
        app.typeKey(way == .back ? .leftArrow : .rightArrow, modifierFlags: .command)
    }

    /// Pulls the right edge of the window to the left until everything stands in one column.
    ///
    /// An option for the place, as for a wide window, loses against what the system remembers of
    /// the tests before.
    func makeNarrow() {
        let window = app.windows["main"]
        let (middle, width, moment) = (0.5, 440.0, 0.3)
        window.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: middle))
            .withOffset(CGVector(dx: -1, dy: 0))
            .click(
                forDuration: moment,
                thenDragTo: window.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: middle))
                    .withOffset(CGVector(dx: width, dy: 0)),
                withVelocity: .default,
                thenHoldForDuration: moment,
            )
    }

    /// Opens the window with the settings.
    func openSettings() { app.typeKey(",", modifierFlags: .command) }

    /// Closes the window with the settings, which lies in front.
    func closeSettings() { app.typeKey("w", modifierFlags: .command) }
}
