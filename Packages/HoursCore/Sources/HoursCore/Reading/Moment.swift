public import Foundation

/// What is true right now, whatever the last reading says.
///
/// A look at the calendars and its evaluation take time. The day, the time zone and the access are
/// known at once, so a moment is newer than any reading and says whether the reading still counts.
public struct Moment: Hashable, Sendable {
    /// The day that it is.
    public let today: Day
    /// The clock of the time zone that the device is in.
    public let clock: DayClock
    /// Whether the app may read the events.
    public let access: CalendarAccess

    /// Why no figure may be shown at this moment, or nil with access.
    ///
    /// It needs no reading, so the figures can go as soon as the access ends.
    public var missingAccess: Cause? {
        Cause(access)
    }

    /// Creates a moment.
    ///
    /// - Parameters:
    ///   - time: The current time.
    ///   - clock: The clock of the time zone that the device is in.
    ///   - access: Whether the app may read the events.
    public init(at time: Date, clock: DayClock, access: CalendarAccess) {
        today = clock.day(of: time)
        self.clock = clock
        self.access = access
    }

    /// Returns whether a reading still counts at this moment.
    ///
    /// With another access or in another time zone it does not, because its figures belong to days
    /// that start at other times, or its cause has gone. The next reading then takes its place. A
    /// new day makes no figure wrong.
    public func confirms(_ reading: Reading) -> Bool {
        reading.snapshot.access == access && reading.snapshot.clock == clock
    }
}
