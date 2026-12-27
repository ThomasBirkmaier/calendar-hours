import Foundation

extension InventedApp {
    /// How long a slow simulator may take to show something.
    static let patience: TimeInterval = 30
    /// The button that leads to the settings of the device.
    static let systemSettings = "Open Settings"

    /// Both windows take the whole display, and need no options for that.
    static let wide: [String] = []
    static let narrow: [String] = []

    /// Returns whether a figure stands open for good, which none does on a phone.
    static func isAlwaysOpen(_: Figure) -> Bool { false }

    /// Returns how this week is spoken.
    static func week(target: String) -> String {
        "This week, 11 to 17 January: actual 37.5 hours, target \(target)"
    }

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
