import HoursScreen
import SwiftUI

/// Asks with the alert of the system whether all settings are to be deleted, and deletes them.
///
/// It belongs to the window that shows the settings. Each window has one, and only one asks.
struct DeletionAlert: ViewModifier {
    /// The run of the app, which says when to ask.
    let session: Session
    /// Whether the window holds nothing but the settings, beside the one with the figures.
    let isBeside: Bool

    /// Whether this window asks now.
    var isAsked: Binding<Bool> {
        Binding {
            // The place of the settings is read only while something asks: it changes with every
            // picture of a movement.
            session.asksForDeletion && (session.screen.place.beside != nil) == isBeside
        } set: { isAsking in
            session.asksForDeletion = isAsking
        }
    }

    func body(content: Content) -> some View {
        content.alert(
            Text(verbatim: DeletionQuestion.title),
            isPresented: isAsked,
        ) {
            Button(DeletionQuestion.cancel, role: .cancel) {
                // The system closes the alert, and everything stays as it was.
            }
            Button(DeletionQuestion.confirm, role: .destructive) { session.deleteSettings() }
        } message: {
            Text(verbatim: DeletionQuestion.text)
        }
    }
}
