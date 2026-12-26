#if os(macOS)
    import HoursDevice
    import HoursScreen
    import SwiftUI

    /// What the window of the settings shows: their sentences, and at the first start the button
    /// that sets what the app has found.
    struct SettingsWindow: View {
        /// The run of the app whose settings they are.
        let session: Session
        /// What the main window tells of the screen.
        let window: WindowState
        @State
        private var anchor = SettingsAnchor()
        @Environment(\.dismiss)
        private var dismiss
        @Environment(\.openURL)
        private var openURL
        @Environment(\.colorScheme)
        private var scheme
        @Environment(\.colorSchemeContrast)
        private var contrast

        var body: some View {
            let figures = window.bar.figures
            Group {
                if let page = figures?.settingsBeside {
                    SettingsSheet(
                        page: page,
                        start: figures?.start,
                        highest: anchor.highest,
                        formats: session.formats,
                        take: take,
                    )
                    .modifier(SettingsKeys(page: page, session: session, take: take) { dismiss() })
                } else {
                    Color.clear.frame(height: SettingsWindowDesign.empty)
                }
            }
            .frame(width: SettingsWindowDesign.width)
            .modifier(Look())
            .modifier(FrontWatch())
            .modifier(DeletionAlert(session: session, isBeside: true))
            .environment(\.calendarColors, session.model.colors)
            .background(TonePalette(scheme, contrast).settings, ignoresSafeAreaEdges: .all)
            .background { SettingsWatch(session: session) { dismiss() } }
            .onAppear { anchor.watch(NSApplication.shared.settingsWindow) }
            .onDisappear { anchor.end() }
        }

        private func take(_ tap: Tap) {
            session.take(tap) {
                // Only one word here leads out of the app, to the page that says what it stores.
                if let page = URL.privacyPolicy { openURL(page) }
            }
        }
    }
#endif
