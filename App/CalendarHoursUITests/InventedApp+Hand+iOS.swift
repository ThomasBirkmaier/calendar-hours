import XCUIAutomation

extension InventedApp {
    /// How long a slow simulator may take to show something.
    static let patience: TimeInterval = 30
    /// The button that leads to the settings of the device.
    static let systemSettings = "Open Settings"

    /// The window takes the whole display, and needs no options for that.
    static let wide: [String] = []

    /// Returns whether a figure stands open for good, which none does on a phone.
    static func isAlwaysOpen(_: Figure) -> Bool { false }

    /// Returns how this week is spoken.
    static func week(target: String) -> String {
        "This week, 11 to 17 January: actual 37.5 hours, target \(target)"
    }

    /// Swipes across the figures of the week, which leads to the next one on the way.
    func go(_ way: Way) { go(way, over: .hoursOfWeek) }

    /// Swipes across the row of a figure, which goes on by its week, its month or its year.
    func go(_ way: Way, over figure: Figure) {
        flick(way, in: app, at: self.figure(figure).frame.midY / app.frame.height)
    }

    /// Opens the settings.
    func openSettings() { press("settings") }

    /// Closes the settings.
    func closeSettings() { press("settings") }
}
