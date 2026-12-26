#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// What stands at the top of the menu “Edit”.
    ///
    /// The only thing that can come back is a weekly target, as long as the settings offer it.
    struct UndoItems: View {
        /// The session whose settings they are.
        let session: Session

        var body: some View {
            let undo = session.desk.shown.undo
            Button(MenuWords.undo) {
                if let undo { session.take(.target(undo)) }
            }
            .keyboardShortcut("z")
            .disabled(undo == nil)
            Button(MenuWords.redo) {
                // Nothing that has come back can go again.
            }
            .keyboardShortcut("z", modifiers: [.command, .shift])
            .disabled(true)
        }
    }
#endif
