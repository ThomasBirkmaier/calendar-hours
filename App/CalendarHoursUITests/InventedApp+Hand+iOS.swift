import XCUIAutomation

extension InventedApp {
    /// How long a slow simulator may take to show something.
    static let patience: TimeInterval = 30
    /// The button that leads to the settings of the device.
    static let systemSettings = "Open Settings"

    /// Returns whether a figure stands open for good, which none does on a phone.
    static func isAlwaysOpen(_: Figure) -> Bool { false }

    /// Swipes across above the strip, which leads to the next week, month or year on the way.
    func go(_ way: Way) {
        let height = 0.2
        flick(way, in: app, at: height)
    }

    /// Opens the settings.
    func openSettings() { press("settings") }

    /// Closes the settings.
    func closeSettings() { press("settings") }
}
