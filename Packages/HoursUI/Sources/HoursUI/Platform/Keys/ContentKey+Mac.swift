#if os(macOS)
    import SwiftUI

    extension ContentKey {
        /// The keys that have a meaning.
        static let all: Set<KeyEquivalent> = [
            .leftArrow, .rightArrow, .pageUp, .pageDown, .upArrow, .downArrow,
        ]
        /// The keys that give each of these another meaning while they are held.
        static let others: EventModifiers = [.command, .control, .option, .shift]

        /// Returns whether it moves the weeks while something has the focus.
        ///
        /// On a day, up and down lead to the day above or below.
        func counts(at stop: ContentStop?) -> Bool {
            if case .weeks = self { true } else { stop != .days }
        }
    }
#endif
