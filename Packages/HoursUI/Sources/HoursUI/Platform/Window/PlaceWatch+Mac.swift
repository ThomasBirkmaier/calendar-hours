#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Tells the menus where the person is, and the bar what the app has to say.
    ///
    /// It is a view of its own, because it is asked anew in every frame while something moves.
    struct PlaceWatch: View {
        /// The run of the app that is shown.
        let session: Session
        /// What the menus tell of the screen.
        let window: WindowState

        private var notices: [Notice] {
            session.missingAccess?.notices ?? window.bar.figures?.notices ?? []
        }

        var body: some View {
            Color.clear
                .onChange(of: session.screen.place, initial: true) { window.place = $1 }
                .onChange(of: notices, initial: true) { window.notices = $1 }
        }
    }
#endif
