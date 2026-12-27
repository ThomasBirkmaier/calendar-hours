#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// Keeps the settings open as long as their window is, and the window as long as they are.
    ///
    /// It is a view of its own, so that the sentences are not made anew each time that the strip
    /// moves.
    struct SettingsWatch: View {
        /// The session whose settings they are.
        let session: Session
        /// Closes the window.
        let close: () -> Void

        private var isOpen: Bool { session.screen.place.beside != nil }
        /// Tells each time that an alert has gone from a window.
        private var alertEnds: NotificationCenter.Publisher {
            NotificationCenter.default.publisher(for: NSWindow.didEndSheetNotification)
        }

        var body: some View {
            Color.clear
                .onAppear { if !isOpen { toggle() } }
                .onDisappear { if isOpen { toggle() } }
                .onChange(of: isOpen) { if !$1 { close() } }
                // As long as an alert covers it, a window does not close.
                .onReceive(alertEnds) { _ in if !isOpen { close() } }
                // Without access to the calendars there is nothing to set.
                .onChange(of: session.hasAccess) { if !$1, isOpen { toggle() } }
        }

        private func toggle() { session.take(.tap(.settings(nil))) }
    }
#endif
