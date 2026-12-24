import os

extension Logger {
    /// Takes what goes wrong with the settings, never the settings themselves.
    static let settings = Self(subsystem: "HoursDevice", category: "settings")
}
