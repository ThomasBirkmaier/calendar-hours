public import HoursCore

/// Where the calendars and their events come from.
///
/// A source only reads. Nothing here creates, changes or deletes an event.
public protocol CalendarSource: Sendable {
    /// Whether the app may read the events at the moment.
    ///
    /// The answer comes at once, also while the source is busy with a snapshot.
    var access: CalendarAccess { get }

    /// Lets the system ask the user for the access, if it is undecided.
    ///
    /// - Returns: The access after the answer of the user.
    /// - Throws: The error of the system when it could not ask.
    func requestAccess() async throws -> CalendarAccess

    /// Returns the access, the calendars and the events of some days as they are at one moment.
    ///
    /// It never runs on the main actor, because the first look after a start can take seconds.
    ///
    /// - Parameters:
    ///   - days: The ranges of days, none of them longer than four years, because EventKit leaves
    ///     out what lies later.
    ///   - clock: The clock of the time zone that the device is in.
    /// - Returns: The snapshot. Cancelled events and events that the user has declined are not in
    ///   it.
    @concurrent
    func snapshot(of days: [ClosedRange<Day>], clock: DayClock) async -> Snapshot

    /// Returns a stream that says when the events, the calendars or the access may have changed.
    ///
    /// It starts with a value, so that nothing gets lost that changed before it listened. Several
    /// changes in a short time can lead to one value.
    func changes() -> AsyncStream<Void>
}
