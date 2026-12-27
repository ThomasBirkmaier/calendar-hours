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
    /// Those of them that take whole days, which are few.
    ///
    /// A frame can ask for the titles among them, so they are not looked for each time.
    public let allDayEvents: [CalendarEvent]

    /// Asks a store for everything that belongs to one moment.
    ///
    /// When the store changes between two answers, they do not fit together. A listed calendar can
    /// then have lost its events, and its hours would be missing without a cause. So the store is
    /// asked once more. If it changes then as well, only the calendars count that were listed both
    /// before and after the events. Any other one is missing, which is a cause and leads to no
    /// figure instead of a wrong zero. Only what goes and comes back unchanged within one look
    /// stays unnoticed.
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
        allDayEvents = look.events.filter(\.isAllDay)
    }
}
