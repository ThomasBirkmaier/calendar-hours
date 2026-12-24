import HoursScreen

/// What a finger or a pointer does on the strip.
enum Touch: Equatable {
    /// The first finger came down a number of seconds ago.
    case lands(delay: Double)
    /// The last finger is lifted or taken away by the system.
    ///
    /// It says where the tap was, from the upper left corner of the strip, when a single finger has
    /// hardly moved.
    case leaves(tap: Spot?)
}
