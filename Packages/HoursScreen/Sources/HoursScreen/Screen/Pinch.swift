/// What two fingers on the strip do.
public enum Pinch: Hashable, Sendable {
    /// Both are down.
    case begins
    /// They have spread by a factor since they were down, more than 1 when they are further apart.
    case moves(Double)
    /// They are lifted.
    case ends
    /// The system takes them away, for example for a gesture of its own.
    case lost
}
