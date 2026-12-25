#if os(iOS)
    import SwiftUI

    extension Hold {
        /// What the finger feels at each week that passes, or nil while no finger moves the strip.
        var weekTap: SensoryFeedback? { hasFinger ? .selection : nil }
    }
#endif
