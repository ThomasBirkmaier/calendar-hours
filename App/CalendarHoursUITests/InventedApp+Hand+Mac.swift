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
    static let wide = anew + [frame, "0 0 1120 720 0 0 1120 743 "]
    /// Starts with a window in which everything stands in one column, as on an iPhone.
    static let narrow = anew + [frame, "0 0 440 720 0 0 1120 743 "]
    /// Keeps the system from bringing back the window of the last test, which would win over its
    /// place.
    private static let anew = ["-ApplePersistenceIgnoreState", "YES"]
    /// The name by which the system keeps the place of the window, over which an option wins.
    private static let frame = "-NSWindow Frame main"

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

    /// Opens the window with the settings.
    func openSettings() { app.typeKey(",", modifierFlags: .command) }

    /// Closes the window with the settings, which lies in front.
    func closeSettings() { app.typeKey("w", modifierFlags: .command) }
}
