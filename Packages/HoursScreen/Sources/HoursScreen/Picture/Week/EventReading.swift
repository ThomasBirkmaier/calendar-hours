/// An event of the days that always stand whose times and name are read above them, because it was
/// chosen or a pointer lies on it.
public struct EventReading: Hashable, Sendable {
    /// The event, among those that stand in the row of its day.
    public let event: DayEvent
    /// How much is seen of what tells of it, from 0 to 1.
    ///
    /// It has no place on the way between two events, so one goes where it stands, and the next one
    /// comes in its own place.
    public let seen: Double

    /// Creates the reading of an event.
    public init(_ event: DayEvent, seen: Double) {
        self.event = event
        self.seen = seen
    }
}
