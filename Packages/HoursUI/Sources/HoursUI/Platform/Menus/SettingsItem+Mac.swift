#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The entry of the menu that opens the settings in the window, or closes them.
    ///
    /// It does what the button in the bar does, but for the first start, where it confirms nothing.
    struct SettingsItem: View {
        /// The session that opens them.
        let session: Session
        /// What the menus tell of the screen.
        let window: WindowState

        var body: some View {
            Button(MenuWords.settings) {
                session.closeRules()
                session.take(.tap(.settings(nil)))
            }
            .keyboardShortcut(",")
            .disabled(window.bar.figures == nil)
        }
    }
#endif
