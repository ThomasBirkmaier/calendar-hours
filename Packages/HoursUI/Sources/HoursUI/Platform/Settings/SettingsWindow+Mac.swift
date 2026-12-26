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
        @Environment(\.colorScheme)
        private var scheme
        @Environment(\.colorSchemeContrast)
        private var contrast

        private var isOpen: Bool { session.screen.place.beside != nil }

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
            .environment(\.calendarColors, session.model.colors)
            .background(TonePalette(scheme, contrast).settings, ignoresSafeAreaEdges: .all)
            .onAppear {
                anchor.watch(NSApplication.shared.settingsWindow)
                if !isOpen { toggle() }
            }
            .onDisappear {
                anchor.end()
                if isOpen { toggle() }
            }
            .onChange(of: isOpen) { if !$1 { dismiss() } }
            .sensoryFeedback(.selection, trigger: session.desk.changes)
        }

        private func toggle() { session.take(.tap(.settings(nil))) }

        private func take(_ tap: Tap) {
            session.take(tap) {
                // No word of the settings leads to those of the system.
            }
        }
    }
#endif
