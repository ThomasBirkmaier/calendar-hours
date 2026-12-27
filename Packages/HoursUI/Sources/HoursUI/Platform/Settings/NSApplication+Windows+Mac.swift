#if os(macOS)
    import AppKit

    extension NSApplication {
        /// The name by which the system knows the window of the settings.
        private static let settings = "com_apple_SwiftUI_Settings_window"

        /// The window with the figures, or nil before it is there.
        var figuresWindow: NSWindow? { window(MainWindow.id) }
        /// The window of the settings, or nil before it has been opened.
        var settingsWindow: NSWindow? { window(Self.settings) }

        private func window(_ name: String) -> NSWindow? {
            windows.first { $0.identifier?.rawValue == name }
        }
    }
#endif
