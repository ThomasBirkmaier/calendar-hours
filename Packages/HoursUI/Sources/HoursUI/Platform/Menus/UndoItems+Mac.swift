#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// What stands at the top of the menu “Edit”.
    ///
    /// The only thing that can come back is a weekly target, as long as the settings offer it.
    struct UndoItems: View {
        /// The session whose settings they are.
        let session: Session
        /// What the main window tells of the screen.
        let window: WindowState

        /// The target that comes back, or nil without one or while the settings are closed.
        var undo: TargetChange? {
            window.place?.isInSettings == true ? session.desk.shown.undo : nil
        }

        var body: some View {
            let target = undo
            Button(MenuWords.undo) {
                if let target { session.take(.target(target)) }
            }
            .keyboardShortcut("z")
            .disabled(target == nil)
            Button(MenuWords.redo) {
                // Nothing that has come back can go again.
            }
            .keyboardShortcut("z", modifiers: [.command, .shift])
            .disabled(true)
        }
    }
#endif
