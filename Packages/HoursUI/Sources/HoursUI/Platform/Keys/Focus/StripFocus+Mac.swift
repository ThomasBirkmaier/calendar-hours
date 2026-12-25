#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// Gives the strip the focus at the start, and its ring the form of the glass.
    struct StripFocus: ViewModifier {
        /// The form of the glass inside of the strip.
        private struct Ring: Shape {
            let runner: Runner
            /// How far the strip is away from the top of the screen.
            let top: Double

            func path(in _: CGRect) -> Path {
                let glass = CGRect(runner.rest).offsetBy(dx: 0, dy: -top)
                return Path(
                    roundedRect: glass,
                    cornerRadius: runner.radius,
                    style: .circular,
                )
            }
        }

        /// The session whose weeks the strip shows.
        let session: Session
        @Environment(\.contentStop)
        private var stop

        /// The glass once everything rests.
        private var runner: Runner {
            let moment = session.moment(ofFrame: session.restsFrom)
            return session.picture.runner(on: session.screen.scale(at: moment), isBent: false)
        }

        func body(content: Content) -> some View {
            content
                .contentShape(.focusEffect, Ring(runner: runner, top: session.stripTop))
                .focusable(interactions: .edit)
                .focused(stop, equals: .strip)
                // The strip appears only once the window has a size, too late for a default focus.
                .onAppear { stop.wrappedValue = .strip }
        }
    }
#endif
