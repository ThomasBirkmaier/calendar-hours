#if os(macOS)
    import SwiftUI

    /// The entry of the menu that opens the settings, or brings their window to the front.
    struct SettingsItem: View {
        /// The session that opens them.
        let session: Session
        /// What the menus tell of the screen.
        let window: WindowState

        var body: some View {
            Button(MenuWords.settings) {
                session.closeRules()
                session.callSettings(nil)
            }
            .keyboardShortcut(",")
            .disabled(window.bar.figures == nil)
        }
    }
#endif
