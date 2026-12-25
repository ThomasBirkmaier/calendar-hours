#if os(macOS)
    import SwiftUI

    /// What a key without the Command key does to the weeks.
    enum ContentKey: Equatable {
        /// The strip goes a number of weeks on, or back for a negative number.
        case weeks(Int)
        /// The strip frames the next longer time.
        case longer
        /// The strip frames the next shorter time.
        case shorter

        private static let page = 4

        /// The keys that have a meaning.
        static let all: Set<KeyEquivalent> = [
            .leftArrow, .rightArrow, .pageUp, .pageDown, .upArrow, .downArrow,
        ]
        /// The keys that give each of these another meaning while they are held.
        static let others: EventModifiers = [.command, .control, .option, .shift]

        /// Creates what a key does, or nil when it has no meaning.
        init?(_ key: KeyEquivalent) {
            switch key {
            case .leftArrow: self = .weeks(-1)
            case .rightArrow: self = .weeks(1)
            case .pageUp: self = .weeks(-Self.page)
            case .pageDown: self = .weeks(Self.page)
            case .upArrow: self = .longer
            case .downArrow: self = .shorter
            default: return nil
            }
        }

        /// Returns whether it moves the weeks while something has the focus.
        ///
        /// On a day, up and down lead to the day above or below.
        func counts(at stop: ContentStop?) -> Bool {
            if case .weeks = self { true } else { stop != .days }
        }
    }
#endif
