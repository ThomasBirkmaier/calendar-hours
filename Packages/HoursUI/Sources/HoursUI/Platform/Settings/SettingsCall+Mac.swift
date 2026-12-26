#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Opens the window of the settings, or brings it to the front, when something in the window
    /// with the figures or in the menu leads to them.
    struct SettingsCall: ViewModifier {
        /// The session whose settings they are.
        let session: Session
        /// What the main window tells of the screen.
        let window: WindowState
        @Environment(\.openSettings)
        private var openSettings

        func body(content: Content) -> some View {
            content
                .onChange(of: window.place?.beside != nil, initial: true) { _, isOpen in
                    if isOpen { openSettings() }
                }
                .onChange(of: session.settingsCalls) { openSettings() }
        }
    }
#endif
