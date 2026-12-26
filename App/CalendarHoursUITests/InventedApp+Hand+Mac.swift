import XCUIAutomation

extension InventedApp {
    /// How long a Mac may take to show something.
    ///
    /// Each minute of its time costs money.
    static let patience: TimeInterval = 8
    /// The button that leads to the settings of the device.
    static let systemSettings = "Open System Settings"

    /// Returns whether a figure stands open for good, as the week does in the wide window of the
    /// first start.
    static func isAlwaysOpen(_ figure: Figure) -> Bool { figure == .hoursOfWeek }

    /// Goes to the next week, month or year on the way with the keys of the menu.
    func go(_ way: Way) {
        app.typeKey(way == .back ? .leftArrow : .rightArrow, modifierFlags: .command)
    }

    /// Opens the window with the settings.
    func openSettings() { app.typeKey(",", modifierFlags: .command) }

    /// Closes the window with the settings, which lies in front.
    func closeSettings() { app.typeKey("w", modifierFlags: .command) }
}
