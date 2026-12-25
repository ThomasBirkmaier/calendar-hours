#if os(iOS)
    import HoursScreen
    import SwiftUI

    /// The menu whose keys go through time.
    struct TimeCommands: Commands {
        /// The session that takes the steps.
        let session: Session
        /// The strip, which tells how far they go.
        let strip: StripValue

        var body: some Commands {
            CommandMenu("Go") {
                ForEach(TimeStep.allCases, id: \.self) { step in
                    Button(step.name(on: strip)) { session.take(step.step) }
                        .keyboardShortcut(step.key)
                }
                .disabled(!session.hasAccess)
            }
        }
    }
#endif
