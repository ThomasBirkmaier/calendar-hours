/// A place that holds calendars and answers only one question after the other.
///
/// Its content can change between two answers. `Snapshot` puts the questions so that this shows.
public protocol CalendarStore {
    /// Whether the app may read the events at the moment.
    var access: CalendarAccess { get }

    /// The calendars that can hold events. It is asked for only with access.
    var calendars: [DeviceCalendar] { get }

    /// Returns the events that touch a range of days. It is asked only with access.
    ///
    /// An event that has only its start or its end in common with the days may be among them.
    func events(on days: ClosedRange<Day>, clock: DayClock) -> [CalendarEvent]
}
