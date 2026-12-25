#if os(macOS)
    import SwiftUI

    extension Hold {
        /// What the hand feels at each week that passes, or nil while no hand moves the strip.
        ///
        /// Only a trackpad with a finger on it can give it.
        var weekTap: SensoryFeedback? { isHeld ? .alignment : nil }
    }
#endif
