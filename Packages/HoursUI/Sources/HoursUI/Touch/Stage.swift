/// How far a gesture is, whatever system reports it.
enum Stage: Equatable {
    case begins
    case goesOn
    case ends
    /// The system takes the touches away, for example for a gesture of its own.
    case isLost
}
