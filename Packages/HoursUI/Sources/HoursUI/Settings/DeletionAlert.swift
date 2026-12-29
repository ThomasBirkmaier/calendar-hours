import HoursScreen
import SwiftUI

/// Asks with the alert of the system whether all settings are to be deleted, and deletes them.
///
/// It belongs to the window that shows the settings.
struct DeletionAlert: ViewModifier {
    /// The run of the app, which says when to ask.
    @Bindable
    var session: Session

    func body(content: Content) -> some View {
        content.alert(
            Text(verbatim: DeletionQuestion.title),
            isPresented: $session.asksForDeletion,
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
