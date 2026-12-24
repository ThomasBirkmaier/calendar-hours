public import Foundation

/// What the calendars of the device hold, with the access to them, at one moment.
///
/// Every event names a calendar that is among the calendars. Without access there are neither.
public struct Snapshot: Hashable, Sendable {
    /// When the calendars were asked.
    public let time: Date
    /// The clock of the time zone in which the days are counted.
    ///
    /// Its time zone is the one in which times and dates of this snapshot are written.
    public let clock: DayClock
    /// The days whose events were asked for.
    public let days: [ClosedRange<Day>]
    /// Whether the app may read the events.
    public let access: CalendarAccess
    /// The calendars of the device.
    public let calendars: [DeviceCalendar]
    /// The events that touch the days, each one once, also when it touches several of the ranges.
    public let events: [CalendarEvent]

    /// Asks a store for everything that belongs to one moment.
    ///
    /// When the store changes between two answers, they do not fit together. An event can then name
    /// a calendar that is not listed, and its hours would be missing without a cause. So the store
    /// is asked once more. If that fails too, the calendar of the event is added to the list. Then
    /// a calendar can be there twice, which counts as missing, and never as a true zero.
    ///
    /// - Parameters:
    ///   - days: The ranges of days whose events are needed.
    ///   - clock: The clock of the time zone in which the days are counted.
    ///   - time: The current time.
    ///   - store: The place that holds the calendars.
    public init(
        of days: [ClosedRange<Day>],
        clock: DayClock,
        at time: Date,
        in store: some CalendarStore,
    ) {
        let first = Look(at: days, clock: clock, in: store)
        let look = first.isOfOneState ? first : Look(at: days, clock: clock, in: store)
        self.time = time
        self.clock = clock
        self.days = days
        access = look.access
        calendars = look.calendars
        events = look.events
    }
}
