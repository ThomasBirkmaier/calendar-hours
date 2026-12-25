#if os(iOS)
    import SwiftUI

    /// The menu whose keys go through time.
    struct TimeCommands: Commands {
        /// The session that takes the steps.
        let session: Session

        var body: some Commands {
            CommandMenu("Go") {
                ForEach(TimeStep.allCases, id: \.self) { step in
                    Button(step.title) { session.take(step.step) }
                        .keyboardShortcut(step.key)
                }
                .disabled(!session.hasAccess)
            }
        }
    }
#endif
