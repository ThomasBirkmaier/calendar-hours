#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Tells the menus where the person is.
    ///
    /// It is a view of its own, because it is asked anew in every frame while something moves.
    struct PlaceWatch: View {
        /// The run of the app that is shown.
        let session: Session
        /// What the menus tell of the screen.
        let window: WindowState

        var body: some View {
            Color.clear
                .onChange(of: session.screen.place, initial: true) { window.place = $1 }
        }
    }
#endif
