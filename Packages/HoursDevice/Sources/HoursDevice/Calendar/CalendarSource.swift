public import HoursCore

/// Where the calendars and their events come from.
///
/// A source only reads. Nothing here creates, changes or deletes an event.
public protocol CalendarSource: Sendable {
    /// Whether the app may read the events at the moment.
    var access: CalendarAccess { get async }

    /// The calendars that hold events, none without access.
    var calendars: [DeviceCalendar] { get async }

    /// Lets the system ask the user for the access, if it is undecided.
    ///
    /// - Returns: The access after the answer of the user.
    /// - Throws: The error of the system when it could not ask.
    func requestAccess() async throws -> CalendarAccess

    /// Returns the events that touch a range of days.
    ///
    /// - Parameters:
    ///   - days: The days of at most four years, because EventKit leaves out what lies later.
    ///   - clock: The clock of the time zone that the device is in.
    /// - Returns: The events, none without access. Cancelled events and events that the user has
    ///   declined are not among them.
    func events(on days: ClosedRange<Day>, clock: DayClock) async -> [CalendarEvent]

    /// Returns a stream that says when the events, the calendars or the access may have changed.
    ///
    /// It starts with a value, so that nothing gets lost that changed before it listened. Several
    /// changes in a short time can lead to one value.
    func changes() -> AsyncStream<Void>
}
