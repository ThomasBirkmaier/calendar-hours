#if os(macOS)
    import Foundation

    /// What the turns of a wheel or the swipes of two fingers mean for the strip.
    enum Swipe: Equatable {
        /// Two fingers take hold of the strip.
        case begins
        /// They move it by a number of points.
        case moves(Double)
        /// Their momentum moves it on by a number of points.
        case runsOn(Double)
        /// A wheel goes on by a number of weeks, or back for a negative number.
        case turns(weeks: Int)
    }
#endif
