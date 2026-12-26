/// What the calendars of the device hold with a time, whatever the user has set.
///
/// The settings offer the calendars by it, also those that are left out. No figure depends on it.
public struct CalendarUse: Hashable, Sendable {
    /// The calendars with a timed event in the last, this or the next calendar year.
    ///
    /// Three years, because in January this year is still empty.
    public let calendars: Set<CalendarID>
    /// The calendar hours in this year of each calendar with a timed event in it.
    ///
    /// They are those of the other calendars while this year is open.
    public let hours: [CalendarID: Duration]

    /// Adds up what the calendars held at one moment.
    ///
    /// It can take longer than a frame, so it does not belong on the main actor.
    public init(_ snapshot: Snapshot) {
        let year = Period(.year, containing: snapshot.clock.day(of: snapshot.time))
        let years =
            year.advanced(by: -1).days.lowerBound...year.advanced(by: 1).days.upperBound
        let used = EventIndex(snapshot.events, clock: snapshot.clock).others
        calendars = Set(used.filter { $0.value.sum(over: years) != nil }.keys)
        hours = used.compactMapValues { $0.sum(over: year.days) }
    }

    /// Returns calendars in the order in which the settings offer them.
    ///
    /// It is that of the list of the other calendars: the one with the most hours in this year
    /// comes first, and those with the same hours follow the alphabet. Those without a timed event
    /// in this year come last.
    public func sorted(_ all: [DeviceCalendar]) -> [DeviceCalendar] {
        all.sorted { left, right in
            let none = Duration.seconds(-1)
            return (hours[right.id] ?? none, left.sortedTitle, left.description.account)
                < (hours[left.id] ?? none, right.sortedTitle, right.description.account)
        }
    }
}
