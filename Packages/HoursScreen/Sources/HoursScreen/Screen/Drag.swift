/// What a finger or a pressed pointer does above the strip.
public enum Drag: Hashable, Sendable {
    /// It has moved far enough to show its direction, after it came down at a spot of the screen.
    case begins(Axis, from: Spot? = nil)
    /// It is so many points away from where it began, to the right or down for a positive number.
    case moves(Double)
    /// It is lifted with a speed in points per second.
    case ends(speed: Double)
    /// The system takes it away, for example for a gesture of its own.
    case lost

    /// The direction that it has taken.
    public enum Axis: Hashable, Sendable {
        /// Sideways, through time.
        case across
        /// Up or down, to close and open the week.
        case down
    }

    /// Where it came down, or nil when nobody says so or it has begun before.
    var start: Spot? {
        if case .begins(_, let start) = self { start } else { nil }
    }
}
