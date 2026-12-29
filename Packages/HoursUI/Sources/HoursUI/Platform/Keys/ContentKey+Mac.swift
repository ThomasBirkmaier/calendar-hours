#if os(macOS)
    import SwiftUI

    extension ContentKey {
        /// The keys that have a meaning.
        static let all: Set<KeyEquivalent> = [
            .leftArrow, .rightArrow, .pageUp, .pageDown, .upArrow, .downArrow,
        ]
        /// The keys that give each of these another meaning while they are held.
        static let others: EventModifiers = [.command, .control, .option, .shift]

        /// Returns whether it does something to the weeks while something has the focus.
        ///
        /// On a day, up and down lead to the day above or below. The settings always stand above a
        /// year, so nothing leads to a longer or a shorter time there.
        func counts(at stop: ContentStop?, inSettings: Bool) -> Bool {
            if case .weeks = self { true } else { stop != .days && !inSettings }
        }
    }
#endif
