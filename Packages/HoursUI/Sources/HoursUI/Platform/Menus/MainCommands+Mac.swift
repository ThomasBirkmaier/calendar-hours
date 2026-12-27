#if os(macOS)
    import AppKit
    import HoursScreen
    import SwiftUI

    /// The menus of the app, as far as they are not those of the system.
    struct MainCommands: Commands {
        /// The session that takes the steps.
        let session: Session
        /// What the menus tell of the screen.
        let window: WindowState

        // The builder is named so that the tests also load on the system before this one.
        @CommandsBuilder
        var body: some Commands {
            // Without an item of its own there is no menu “File”, and “Close” is not where people
            // look for it.
            CommandGroup(replacing: .saveItem) {
                Button(MenuWords.close) { NSApplication.shared.keyWindow?.performClose(nil) }
                    .keyboardShortcut("w")
            }
            CommandGroup(replacing: .appSettings) {
                SettingsItem(session: session, window: window)
            }
            CommandGroup(replacing: .undoRedo) { UndoItems(session: session, window: window) }
            CommandGroup(replacing: .toolbar) {
                ViewItems(
                    place: window.place,
                    strip: window.strip ?? session.strip,
                    figures: window.bar.figures,
                    take: session.command,
                )
            }
            CommandGroup(replacing: .help) {
                Button(MenuWords.rules) { session.take(.rules) }
                    .keyboardShortcut("i")
                    .disabled(window.bar.figures == nil)
            }
        }
    }
#endif
