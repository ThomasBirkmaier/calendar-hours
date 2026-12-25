#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// Tells the menu what the strip goes on by.
    ///
    /// It is a view of its own, because it is asked anew in every frame while something moves.
    struct StripWatch: View {
        /// The run of the app that is shown.
        let session: Session
        /// Takes the strip when it goes to another period.
        let tell: (StripValue) -> Void

        var body: some View {
            Color.clear.onChange(of: session.strip, initial: true) { tell($1) }
        }
    }
#endif
