import HoursScreen

/// What a finger or a pointer does on the strip.
enum Touch: Equatable {
    /// The first finger came down a number of seconds ago.
    ///
    /// It says where, from the upper left corner of the strip, unless several came at once.
    case lands(delay: Double, spot: Spot?)
    /// The last finger is lifted or taken away by the system.
    ///
    /// It says where the tap was, from the upper left corner of the strip, when a single finger has
    /// hardly moved.
    case leaves(tap: Spot?)

    /// Where a finger has come down on the strip, or nil when none has.
    var finger: Spot? {
        if case .lands(_, let spot) = self { spot } else { nil }
    }
}
