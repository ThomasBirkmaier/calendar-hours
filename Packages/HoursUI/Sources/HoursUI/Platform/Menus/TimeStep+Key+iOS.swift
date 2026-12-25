#if os(iOS)
    import SwiftUI

    extension TimeStep {
        /// The key that does the same together with the Command key, as in the calendar of the
        /// system.
        var key: KeyEquivalent {
            switch self {
            case .back: .leftArrow
            case .today: "t"
            case .forward: .rightArrow
            }
        }
    }
#endif
