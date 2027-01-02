#if os(macOS)
    import SwiftUI

    extension Hold {
        /// What the hand feels at each week that passes, or nil while no hand moves the strip and
        /// no momentum of a trackpad does.
        ///
        /// Only a trackpad with a finger on it can give it, and it does not tell when one leaves.
        var weekTap: SensoryFeedback? { isHeld ? .alignment : nil }
    }
#endif
